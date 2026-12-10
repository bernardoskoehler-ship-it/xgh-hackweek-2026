package com.xgh.nexus.paths;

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

import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.paths.PathsDtos.AssignRequest;
import com.xgh.nexus.paths.PathsDtos.AssignResult;
import com.xgh.nexus.paths.PathsDtos.AttemptRequest;
import com.xgh.nexus.paths.PathsDtos.AttemptResult;
import com.xgh.nexus.paths.PathsDtos.CompletionReport;
import com.xgh.nexus.paths.PathsDtos.CourseDetail;
import com.xgh.nexus.paths.PathsDtos.Enrollment;
import com.xgh.nexus.paths.PathsDtos.ModuleCompleted;
import com.xgh.nexus.paths.PathsDtos.PathCatalog;
import com.xgh.nexus.paths.PathsDtos.PathDetail;
import com.xgh.nexus.paths.PathsDtos.Quiz;
import com.xgh.nexus.paths.PathsDtos.TeamProgress;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;

/** docs/api/trilhas.md. */
@Tag(name = "Trilhas, cursos e progresso")
@RestController
public class PathsController {

	private final PathsService paths;

	public PathsController(PathsService paths) {
		this.paths = paths;
	}

	@Operation(summary = "Minhas trilhas e trilhas abertas")
	@GetMapping("/paths")
	public PathCatalog catalog(@AuthenticationPrincipal CurrentUser me) {
		return paths.catalog(me);
	}

	@Operation(summary = "Detalhe da trilha, com os cursos")
	@GetMapping("/paths/{id}")
	public PathDetail path(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return paths.path(id, me);
	}

	@Operation(summary = "Inscrição livre numa trilha aberta")
	@PostMapping("/paths/{id}/enroll")
	@ResponseStatus(HttpStatus.CREATED)
	public Enrollment enroll(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return paths.enroll(id, me);
	}

	@Operation(summary = "Curso com módulos e situação do quiz")
	@GetMapping("/courses/{id}")
	public CourseDetail course(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return paths.course(id, me);
	}

	@Operation(summary = "Marca um módulo como visto")
	@PostMapping("/modules/{id}/complete")
	public ModuleCompleted completeModule(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return paths.completeModule(id, me);
	}

	@Operation(summary = "Perguntas do quiz (sem a resposta certa)")
	@GetMapping("/courses/{id}/quiz")
	public Quiz quiz(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return paths.quiz(id, me);
	}

	@Operation(summary = "Envia as respostas do quiz")
	@PostMapping("/courses/{id}/quiz/attempts")
	@ResponseStatus(HttpStatus.CREATED)
	public AttemptResult attempt(@PathVariable Long id, @RequestBody AttemptRequest request,
			@AuthenticationPrincipal CurrentUser me) {
		return paths.attempt(id, request.answers(), me);
	}

	@Operation(summary = "Atribui uma trilha obrigatória a uma pessoa ou a um time (RH)")
	@PreAuthorize("hasRole('RH')")
	@PostMapping("/assignments")
	@ResponseStatus(HttpStatus.CREATED)
	public AssignResult assign(@Valid @RequestBody AssignRequest request) {
		return paths.assign(request);
	}

	@Operation(summary = "Progresso da equipe direta (gestor)")
	@GetMapping("/team/progress")
	public TeamProgress teamProgress(@AuthenticationPrincipal CurrentUser me) {
		return paths.teamProgress(me);
	}

	@Operation(summary = "Status de conclusão de todos (RH)")
	@PreAuthorize("hasRole('RH')")
	@GetMapping("/reports/completion")
	public CompletionReport completion(@RequestParam(required = false) Long teamId) {
		return paths.completion(teamId);
	}
}
