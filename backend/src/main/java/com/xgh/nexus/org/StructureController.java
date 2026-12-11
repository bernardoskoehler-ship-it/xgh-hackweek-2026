package com.xgh.nexus.org;

import java.util.List;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.common.dto.IdName;
import com.xgh.nexus.people.PeopleDtos.PositionItem;
import com.xgh.nexus.people.PeopleDtos.TeamItem;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;

/** docs/api/pessoas.md, seção 8: unidades, cargos e times, só leitura (vêm dos dados de exemplo). */
@Tag(name = "Estrutura da empresa")
@RestController
public class StructureController {

	private final JdbcClient jdbc;

	public StructureController(JdbcClient jdbc) {
		this.jdbc = jdbc;
	}

	@Operation(summary = "Unidades")
	@GetMapping("/units")
	public List<IdName> units() {
		return jdbc.sql("SELECT id, name FROM units ORDER BY id").query(IdName.class).list();
	}

	@Operation(summary = "Cargos, com o próximo cargo da carreira")
	@GetMapping("/positions")
	public List<PositionItem> positions() {
		return jdbc.sql("""
				SELECT p.id, p.name, n.id AS next_id, n.name AS next_name
				FROM positions p LEFT JOIN positions n ON n.id = p.next_position_id
				ORDER BY p.id
				""").query((rs, i) -> new PositionItem(rs.getLong("id"), rs.getString("name"),
				rs.getObject("next_id") == null ? null : new IdName(rs.getLong("next_id"), rs.getString("next_name"))))
				.list();
	}

	@Operation(summary = "Times, com o número de pessoas ativas")
	@GetMapping("/teams")
	public List<TeamItem> teams() {
		return jdbc.sql("""
				SELECT t.id, t.name, COUNT(u.id) AS member_count
				FROM teams t
				LEFT JOIN team_members tm ON tm.team_id = t.id
				LEFT JOIN users u ON u.id = tm.user_id AND u.active
				GROUP BY t.id, t.name
				ORDER BY t.id
				""").query(TeamItem.class).list();
	}
}
