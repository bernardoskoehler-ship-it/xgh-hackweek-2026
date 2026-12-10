package com.xgh.nexus.people;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.people.PeopleDtos.CreatedPersonResponse;
import com.xgh.nexus.people.PeopleDtos.OrgNode;
import com.xgh.nexus.people.PeopleDtos.PersonRequest;
import com.xgh.nexus.people.PeopleDtos.PersonResponse;
import com.xgh.nexus.people.PeopleDtos.PersonSummary;
import com.xgh.nexus.people.PeopleDtos.Profile;
import com.xgh.nexus.people.PeopleDtos.ResponsibilitiesRequest;
import com.xgh.nexus.people.PeopleDtos.ResponsibilitiesResponse;
import com.xgh.nexus.people.PeopleDtos.StatusRequest;
import com.xgh.nexus.people.PeopleDtos.StatusResponse;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;

/** docs/api/pessoas.md, seções 1 a 7. */
@Tag(name = "Pessoas e organograma")
@RestController
public class PeopleController {

	private final PeopleService people;

	public PeopleController(PeopleService people) {
		this.people = people;
	}

	@Operation(summary = "Organograma das pessoas ativas (todos)")
	@GetMapping("/org-chart")
	public List<OrgNode> orgChart() {
		return people.orgChart();
	}

	@Operation(summary = "Perfil de uma pessoa (todos)")
	@GetMapping("/people/{id}")
	public Profile profile(@PathVariable Long id, @AuthenticationPrincipal CurrentUser me) {
		return people.profile(id, me);
	}

	@Operation(summary = "Troca as responsabilidades (só o gestor direto)")
	@PutMapping("/people/{id}/responsibilities")
	public ResponsibilitiesResponse responsibilities(@PathVariable Long id,
			@RequestBody ResponsibilitiesRequest request, @AuthenticationPrincipal CurrentUser me) {
		return people.replaceResponsibilities(id, request.responsibilities(), me);
	}

	@Operation(summary = "Lista de pessoas com filtro (RH)")
	@PreAuthorize("hasRole('RH')")
	@GetMapping("/people")
	public List<PersonSummary> list(@RequestParam(required = false) String q,
			@RequestParam(required = false) Boolean active) {
		return people.list(q, active);
	}

	@Operation(summary = "Cadastra uma pessoa e atribui o onboarding (RH)")
	@PreAuthorize("hasRole('RH')")
	@PostMapping("/people")
	@ResponseStatus(HttpStatus.CREATED)
	public CreatedPersonResponse create(@Valid @RequestBody PersonRequest request) {
		return people.create(request);
	}

	@Operation(summary = "Edita uma pessoa (RH)")
	@PreAuthorize("hasRole('RH')")
	@PutMapping("/people/{id}")
	public PersonResponse update(@PathVariable Long id, @Valid @RequestBody PersonRequest request) {
		return people.update(id, request);
	}

	@Operation(summary = "Ativa ou inativa uma pessoa (RH)")
	@PreAuthorize("hasRole('RH')")
	@PatchMapping("/people/{id}/status")
	public StatusResponse status(@PathVariable Long id, @Valid @RequestBody StatusRequest request,
			@AuthenticationPrincipal CurrentUser me) {
		return people.changeStatus(id, request.active(), me);
	}
}
