package com.xgh.nexus.people;

import java.time.LocalDate;
import java.util.List;

import com.xgh.nexus.common.dto.IdName;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Corpos e respostas de docs/api/pessoas.md. Os nomes dos campos são os do contrato. */
public final class PeopleDtos {

	private PeopleDtos() {
	}

	// ---- Organograma e perfil ----

	public record OrgNode(Long id, String name, String position, String team, String initials,
			List<OrgNode> children) {
	}

	public record Report(Long id, String name, String position) {
	}

	public record Responsibility(Long id, String description) {
	}

	public record CompletedPath(Long id, String title, LocalDate completedAt) {
	}

	public record Profile(Long id, String name, String email, String initials, Role role, boolean active,
			IdName position, IdName unit, List<IdName> teams, IdName manager, LocalDate admissionDate,
			List<Report> directReports, List<Responsibility> responsibilities, List<CompletedPath> completedPaths,
			boolean showEducation, String education, boolean canEditResponsibilities) {
	}

	public record ResponsibilitiesRequest(List<String> responsibilities) {
	}

	public record ResponsibilitiesResponse(Long personId, List<Responsibility> responsibilities) {
	}

	// ---- Cadastro (RH) ----

	public record PersonSummary(Long id, String name, String email, Role role, boolean active, IdName position,
			IdName unit, List<IdName> teams, IdName manager) {
	}

	/** POST e PUT /people. No PUT a senha é opcional; no POST o service exige. */
	public record PersonRequest(
			@NotBlank(message = "Digite o nome completo")
			@Size(min = 3, max = 150, message = "Digite o nome completo")
			String name,

			@NotBlank(message = "Digite um e-mail válido")
			@Email(message = "Digite um e-mail válido")
			@Size(max = 150, message = "Digite um e-mail válido")
			String email,

			@Size(min = 8, max = 72, message = "A senha precisa ter pelo menos 8 caracteres")
			String password,

			@NotNull(message = "Escolha um perfil")
			Role role,

			@NotNull(message = "Escolha um cargo")
			Long positionId,

			@NotNull(message = "Escolha uma unidade")
			Long unitId,

			@NotNull(message = "Escolha os times (pode ser nenhum)")
			List<Long> teamIds,

			Long managerId,
			Long buddyId,

			@NotNull(message = "Data inválida")
			LocalDate admissionDate,

			LocalDate birthDate) {

		public PersonRequest {
			name = name == null ? null : name.trim();
			email = email == null ? null : email.trim().toLowerCase();
		}
	}

	public record OnboardingAssignment(Long pathId, String title, boolean mandatory, String origin,
			LocalDate dueDate) {
	}

	/** Resposta do PUT /people/{id}. */
	public record PersonResponse(Long id, String name, String email, Role role, boolean active, IdName position,
			IdName unit, List<IdName> teams, IdName manager, IdName buddy, LocalDate admissionDate,
			LocalDate birthDate) {
	}

	/** Resposta do POST /people: a mesma do PUT, mais a trilha de onboarding atribuída (RF33). */
	public record CreatedPersonResponse(Long id, String name, String email, Role role, boolean active,
			IdName position, IdName unit, List<IdName> teams, IdName manager, IdName buddy, LocalDate admissionDate,
			LocalDate birthDate, OnboardingAssignment onboardingAssignment) {
	}

	public record StatusRequest(@NotNull(message = "Informe se a pessoa fica ativa") Boolean active) {
	}

	public record StatusResponse(Long id, boolean active) {
	}

	// ---- Estrutura (só leitura) ----

	public record PositionItem(Long id, String name, IdName nextPosition) {
	}

	public record TeamItem(Long id, String name, long memberCount) {
	}
}
