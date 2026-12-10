package com.xgh.nexus.comms;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.comms.CommsDtos.Culture;
import com.xgh.nexus.comms.CommsDtos.MoodRequest;
import com.xgh.nexus.comms.CommsDtos.MoodResponse;
import com.xgh.nexus.comms.CommsDtos.NewsItem;
import com.xgh.nexus.comms.CommsDtos.NewsRequest;
import com.xgh.nexus.comms.CommsDtos.ReplyRequest;
import com.xgh.nexus.comms.CommsDtos.SuggestionCreated;
import com.xgh.nexus.comms.CommsDtos.SuggestionItem;
import com.xgh.nexus.comms.CommsDtos.SuggestionRequest;
import com.xgh.nexus.comms.CommsDtos.SuggestionTracking;
import com.xgh.nexus.comms.CommsDtos.TeamMood;
import com.xgh.nexus.common.security.CurrentUser;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;

/** docs/api/comunicacao.md. */
@Tag(name = "Humor, cultura, notícias e sugestões")
@RestController
public class CommsController {

	private final CommsService comms;

	public CommsController(CommsService comms) {
		this.comms = comms;
	}

	@Operation(summary = "Registra o humor do dia")
	@PostMapping("/moods")
	@ResponseStatus(HttpStatus.CREATED)
	public MoodResponse mood(@Valid @RequestBody MoodRequest request, @AuthenticationPrincipal CurrentUser me) {
		return comms.registerMood(request.value(), me);
	}

	@Operation(summary = "Humor médio da equipe direta, últimos 7 dias (gestor)")
	@GetMapping("/team/mood")
	public TeamMood teamMood(@AuthenticationPrincipal CurrentUser me) {
		return comms.teamMood(me);
	}

	@Operation(summary = "Valores e políticas da empresa")
	@GetMapping("/culture")
	public Culture culture() {
		return comms.culture();
	}

	@Operation(summary = "Notícias que a pessoa pode ver")
	@GetMapping("/news")
	public List<NewsItem> news(@AuthenticationPrincipal CurrentUser me) {
		return comms.news(me);
	}

	@Operation(summary = "Publica uma notícia (RH)")
	@PreAuthorize("hasRole('RH')")
	@PostMapping("/news")
	@ResponseStatus(HttpStatus.CREATED)
	public NewsItem publish(@Valid @RequestBody NewsRequest request, @AuthenticationPrincipal CurrentUser me) {
		return comms.publish(request, me);
	}

	@Operation(summary = "Envia uma sugestão, anônima ou não")
	@PostMapping("/suggestions")
	@ResponseStatus(HttpStatus.CREATED)
	public SuggestionCreated suggest(@Valid @RequestBody SuggestionRequest request,
			@AuthenticationPrincipal CurrentUser me) {
		return comms.suggest(request, me);
	}

	@Operation(summary = "Acompanha uma sugestão pelo protocolo")
	@GetMapping("/suggestions/protocol/{code}")
	public SuggestionTracking track(@PathVariable String code) {
		return comms.track(code);
	}

	@Operation(summary = "Sugestões recebidas (RH)")
	@PreAuthorize("hasRole('RH')")
	@GetMapping("/suggestions")
	public List<SuggestionItem> suggestions(@RequestParam(required = false) String status) {
		return comms.suggestions(status);
	}

	@Operation(summary = "Responde uma sugestão (RH)")
	@PreAuthorize("hasRole('RH')")
	@PostMapping("/suggestions/{id}/reply")
	public SuggestionItem reply(@PathVariable Long id, @Valid @RequestBody ReplyRequest request) {
		return comms.reply(id, request.reply());
	}
}
