package com.xgh.nexus.comms;

import java.security.SecureRandom;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.xgh.nexus.comms.CommsDtos.Culture;
import com.xgh.nexus.comms.CommsDtos.CultureValue;
import com.xgh.nexus.comms.CommsDtos.MoodResponse;
import com.xgh.nexus.comms.CommsDtos.NewsItem;
import com.xgh.nexus.comms.CommsDtos.NewsRequest;
import com.xgh.nexus.comms.CommsDtos.Policy;
import com.xgh.nexus.comms.CommsDtos.SuggestionCreated;
import com.xgh.nexus.comms.CommsDtos.SuggestionItem;
import com.xgh.nexus.comms.CommsDtos.SuggestionRequest;
import com.xgh.nexus.comms.CommsDtos.SuggestionTracking;
import com.xgh.nexus.comms.CommsDtos.TeamMood;
import com.xgh.nexus.common.error.ApiException;
import com.xgh.nexus.common.error.ErrorCode;
import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.common.time.Labels;
import com.xgh.nexus.paths.ProgressService;
import com.xgh.nexus.people.PeopleDirectory;
import com.xgh.nexus.people.Role;

/** docs/api/comunicacao.md: humor, cultura, notícias e sugestões. */
@Service
@Transactional(readOnly = true)
public class CommsService {

	static final int MOOD_PERIOD_DAYS = 7;
	static final int MOOD_MIN_ANSWERS = 3;
	/** Sem 0, O, 1 e I, para não confundir na hora de digitar o protocolo. */
	private static final String PROTOCOL_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
	private static final SecureRandom RANDOM = new SecureRandom();

	private final JdbcClient jdbc;
	private final ProgressService progress;
	private final PeopleDirectory directory;

	public CommsService(JdbcClient jdbc, ProgressService progress, PeopleDirectory directory) {
		this.jdbc = jdbc;
		this.progress = progress;
		this.directory = directory;
	}

	// ---------------------------------------------------------------- humor

	/** RF25, RN30: um registro por pessoa por dia, no fuso de Brasília. */
	@Transactional
	public MoodResponse registerMood(int value, CurrentUser me) {
		LocalDate today = progress.today();
		if (moodOf(me.id(), today) != null) {
			throw new ApiException(ErrorCode.MOOD_ALREADY_REGISTERED);
		}
		var key = new GeneratedKeyHolder();
		jdbc.sql("INSERT INTO moods (user_id, day, value) VALUES (?, ?, ?)").params(me.id(), today, value)
				.update(key, "id");
		return new MoodResponse(key.getKey().longValue(), today, value);
	}

	public Integer moodOf(Long userId, LocalDate day) {
		return jdbc.sql("SELECT value FROM moods WHERE user_id = ? AND day = ?").params(userId, day)
				.query(Integer.class).optional().orElse(null);
	}

	/** RN28: média da equipe direta nos últimos 7 dias; nunca os valores de cada pessoa. */
	public TeamMood teamMood(CurrentUser me) {
		List<Long> reports = directory.directReports(me.id(), directory.all().values()).stream()
				.map(PeopleDirectory.Person::id).toList();
		if (reports.isEmpty()) {
			throw new ApiException(ErrorCode.FORBIDDEN, "Você não tem uma equipe para acompanhar.");
		}
		LocalDate to = progress.today();
		LocalDate from = to.minusDays(MOOD_PERIOD_DAYS - 1);
		record Totals(long answers, Double average) {
		}
		Totals totals = jdbc.sql("""
				SELECT COUNT(*) AS answers, AVG(value) AS average FROM moods
				WHERE user_id IN (:ids) AND day BETWEEN :from AND :to
				""").param("ids", reports).param("from", from).param("to", to)
				.query((rs, n) -> new Totals(rs.getLong("answers"),
						rs.getObject("average") == null ? null : rs.getDouble("average")))
				.single();
		boolean enough = totals.answers() >= MOOD_MIN_ANSWERS;
		Double average = enough ? Math.round(totals.average() * 10) / 10.0 : null;
		return new TeamMood(MOOD_PERIOD_DAYS, from, to, (int) totals.answers(), enough, average);
	}

	// ---------------------------------------------------------------- cultura

	public Culture culture() {
		List<CultureValue> values = jdbc.sql(
				"SELECT id, title, body FROM culture_items WHERE kind = 'VALUE' ORDER BY created_at, position, id")
				.query(CultureValue.class).list();
		List<Policy> policies = jdbc.sql("""
				SELECT id, title, body, file_url, created_at FROM culture_items
				WHERE kind = 'POLICY' ORDER BY created_at DESC, id DESC
				""").query((rs, n) -> new Policy(rs.getLong("id"), rs.getString("title"), rs.getString("body"),
				rs.getString("file_url"), Labels.offset(rs.getObject("created_at", LocalDateTime.class))))
				.list();
		return new Culture(values, policies);
	}

	// ---------------------------------------------------------------- notícias

	private static final String NEWS_SELECT = """
			SELECT n.id, n.title, n.body, n.team_id, t.name AS team_name, a.name AS author_name, n.published_at
			FROM news n
			LEFT JOIN teams t ON t.id = n.team_id
			JOIN users a ON a.id = n.author_id
			""";

	/** RF21: as da empresa toda e as dos times da pessoa. O RH vê todas. Mais novas primeiro. */
	public List<NewsItem> news(CurrentUser me) {
		return news(me.id(), me.is(Role.RH), Integer.MAX_VALUE);
	}

	/** Usado também pela página inicial, que mostra só as da empresa e as dos times da pessoa. */
	public List<NewsItem> news(Long userId, boolean all, int limit) {
		LocalDate today = progress.today();
		return jdbc.sql(NEWS_SELECT + """
				WHERE :all OR n.team_id IS NULL
				   OR n.team_id IN (SELECT team_id FROM team_members WHERE user_id = :user)
				ORDER BY n.published_at DESC, n.id DESC
				LIMIT :limit
				""").param("all", all).param("user", userId).param("limit", limit)
				.query((rs, n) -> newsItem(rs, today)).list();
	}

	/** RF22. Sem agendamento e sem rascunho: publicou, aparece. */
	@Transactional
	public NewsItem publish(NewsRequest req, CurrentUser me) {
		if (req.teamId() != null
				&& jdbc.sql("SELECT COUNT(*) FROM teams WHERE id = ?").param(req.teamId()).query(Long.class).single() == 0) {
			throw ApiException.validation("teamId", "Time não encontrado");
		}
		var key = new GeneratedKeyHolder();
		jdbc.sql("INSERT INTO news (title, body, team_id, author_id, published_at) VALUES (?, ?, ?, ?, ?)")
				.params(req.title(), req.body(), req.teamId(), me.id(), progress.now()).update(key, "id");
		LocalDate today = progress.today();
		return jdbc.sql(NEWS_SELECT + " WHERE n.id = ?").param(key.getKey().longValue())
				.query((rs, n) -> newsItem(rs, today)).single();
	}

	private static NewsItem newsItem(ResultSet rs, LocalDate today) throws SQLException {
		LocalDateTime published = rs.getObject("published_at", LocalDateTime.class);
		return new NewsItem(rs.getLong("id"), rs.getString("title"), rs.getString("body"),
				rs.getObject("team_id", Long.class), rs.getString("team_name"), rs.getString("author_name"),
				Labels.offset(published), Labels.day(published, today));
	}

	// ---------------------------------------------------------------- sugestões

	/** RF26, RN31, RNF18: anônima não grava o autor, nem no banco. */
	@Transactional
	public SuggestionCreated suggest(SuggestionRequest req, CurrentUser me) {
		String protocol = newProtocol();
		LocalDateTime now = progress.now();
		var key = new GeneratedKeyHolder();
		jdbc.sql("""
				INSERT INTO suggestions (protocol, text, anonymous, author_id, status, created_at)
				VALUES (?, ?, ?, ?, 'OPEN', ?)
				""").params(protocol, req.text(), req.anonymous(), req.anonymous() ? null : me.id(), now)
				.update(key, "id");
		return new SuggestionCreated(key.getKey().longValue(), protocol, req.anonymous(), "OPEN", Labels.offset(now));
	}

	/** NX- seguido de 6 caracteres; sorteia de novo no caso (raro) de repetir. */
	String newProtocol() {
		while (true) {
			StringBuilder code = new StringBuilder("NX-");
			for (int i = 0; i < 6; i++) {
				code.append(PROTOCOL_CHARS.charAt(RANDOM.nextInt(PROTOCOL_CHARS.length())));
			}
			String protocol = code.toString();
			if (jdbc.sql("SELECT COUNT(*) FROM suggestions WHERE protocol = ?").param(protocol).query(Long.class)
					.single() == 0) {
				return protocol;
			}
		}
	}

	/** RF27: qualquer pessoa logada com o código. Não diferencia maiúsculas e nunca traz o autor. */
	public SuggestionTracking track(String code) {
		return jdbc.sql("""
				SELECT protocol, text, created_at, status, reply, replied_at FROM suggestions WHERE protocol = ?
				""").param(code.trim().toUpperCase())
				.query((rs, n) -> new SuggestionTracking(rs.getString("protocol"), rs.getString("text"),
						Labels.offset(rs.getObject("created_at", LocalDateTime.class)), rs.getString("status"),
						rs.getString("reply"), Labels.offset(rs.getObject("replied_at", LocalDateTime.class))))
				.optional()
				.orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND, "Nenhuma sugestão com este protocolo."));
	}

	/** Visão do RH: abertas primeiro, depois as mais novas. */
	public List<SuggestionItem> suggestions(String status) {
		if (status != null && !status.equals("OPEN") && !status.equals("ANSWERED")) {
			throw new ApiException(ErrorCode.VALIDATION_ERROR, ErrorCode.VALIDATION_ERROR.defaultMessage(),
					Map.of("status", "Use OPEN ou ANSWERED"));
		}
		return jdbc.sql(SUGGESTION_SELECT + """
				WHERE :status IS NULL OR s.status = :status
				ORDER BY s.status = 'OPEN' DESC, s.created_at DESC, s.id DESC
				""").param("status", status).query(CommsService::suggestionItem).list();
	}

	/** Responder de novo substitui a resposta anterior. */
	@Transactional
	public SuggestionItem reply(Long id, String reply) {
		int updated = jdbc.sql("UPDATE suggestions SET reply = ?, status = 'ANSWERED', replied_at = ? WHERE id = ?")
				.params(reply.trim(), progress.now(), id).update();
		if (updated == 0) {
			throw new ApiException(ErrorCode.NOT_FOUND, "Sugestão não encontrada.");
		}
		return jdbc.sql(SUGGESTION_SELECT + " WHERE s.id = ?").param(id).query(CommsService::suggestionItem)
				.single();
	}

	public long openSuggestions() {
		return jdbc.sql("SELECT COUNT(*) FROM suggestions WHERE status = 'OPEN'").query(Long.class).single();
	}

	private static final String SUGGESTION_SELECT = """
			SELECT s.id, s.protocol, s.text, s.anonymous, u.name AS author_name, s.created_at, s.status, s.reply,
			       s.replied_at
			FROM suggestions s LEFT JOIN users u ON u.id = s.author_id
			""";

	private static SuggestionItem suggestionItem(ResultSet rs, int row) throws SQLException {
		boolean anonymous = rs.getBoolean("anonymous");
		return new SuggestionItem(rs.getLong("id"), rs.getString("protocol"), rs.getString("text"), anonymous,
				anonymous ? null : rs.getString("author_name"),
				Labels.offset(rs.getObject("created_at", LocalDateTime.class)), rs.getString("status"),
				rs.getString("reply"), Labels.offset(rs.getObject("replied_at", LocalDateTime.class)));
	}
}
