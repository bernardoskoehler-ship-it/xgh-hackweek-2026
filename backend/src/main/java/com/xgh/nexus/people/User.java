package com.xgh.nexus.people;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

import com.xgh.nexus.org.Position;
import com.xgh.nexus.org.Team;
import com.xgh.nexus.org.Unit;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

/** Tabela {@code users}. Nunca volta direto na resposta: a senha (hash) não pode sair da API. */
@Entity
@Table(name = "users")
public class User {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;

	@Column(nullable = false, length = 150)
	private String name;

	/** Único (RN01). Guardado em minúsculas. */
	@Column(nullable = false, length = 150, unique = true)
	private String email;

	/** bcrypt (RNF10). */
	@Column(name = "password_hash", nullable = false, length = 100)
	private String passwordHash;

	@Enumerated(EnumType.STRING)
	@Column(nullable = false, length = 20)
	private Role role = Role.COLABORADOR;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "position_id", nullable = false)
	private Position position;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "unit_id", nullable = false)
	private Unit unit;

	/** Gestor direto: no máximo um (RN03). Ciclos são barrados no service (RN04). */
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "manager_id")
	private User manager;

	/** Padrinho (bloco "contacts" da página inicial). */
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "buddy_id")
	private User buddy;

	@ManyToMany(fetch = FetchType.LAZY)
	@JoinTable(name = "team_members",
			joinColumns = @JoinColumn(name = "user_id"),
			inverseJoinColumns = @JoinColumn(name = "team_id"))
	private Set<Team> teams = new LinkedHashSet<>();

	@Column(name = "admission_date", nullable = false)
	private LocalDate admissionDate;

	@Column(name = "birth_date")
	private LocalDate birthDate;

	@Column(length = 500)
	private String education;

	@Column(name = "show_education", nullable = false)
	private boolean showEducation;

	/** Inativar, nunca excluir (RN02). Inativo não entra e perde o acesso na hora. */
	@Column(nullable = false)
	private boolean active = true;

	@Column(name = "created_at", nullable = false, insertable = false, updatable = false)
	private LocalDateTime createdAt;

	@Column(name = "updated_at", nullable = false, insertable = false, updatable = false)
	private LocalDateTime updatedAt;

	protected User() {
	}

	public User(String name, String email, String passwordHash, Role role, Position position, Unit unit,
			LocalDate admissionDate) {
		this.name = name;
		this.email = email;
		this.passwordHash = passwordHash;
		this.role = role;
		this.position = position;
		this.unit = unit;
		this.admissionDate = admissionDate;
	}

	/** Primeira letra do primeiro e do último nome, para o avatar ("Ana Souza" → "AS"). */
	public String initials() {
		String[] parts = name.trim().split("\\s+");
		String first = parts[0].substring(0, 1);
		String last = parts.length > 1 ? parts[parts.length - 1].substring(0, 1) : "";
		return (first + last).toUpperCase();
	}

	/** Times em ordem de id: o primeiro é o "time principal" das telas. */
	public List<Team> teamsById() {
		return teams.stream().sorted(Comparator.comparing(Team::getId)).toList();
	}

	public Long getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public String getEmail() {
		return email;
	}

	public String getPasswordHash() {
		return passwordHash;
	}

	public Role getRole() {
		return role;
	}

	public Position getPosition() {
		return position;
	}

	public Unit getUnit() {
		return unit;
	}

	public User getManager() {
		return manager;
	}

	public void setManager(User manager) {
		this.manager = manager;
	}

	public User getBuddy() {
		return buddy;
	}

	public Set<Team> getTeams() {
		return teams;
	}

	public LocalDate getAdmissionDate() {
		return admissionDate;
	}

	public LocalDate getBirthDate() {
		return birthDate;
	}

	public String getEducation() {
		return education;
	}

	public boolean isShowEducation() {
		return showEducation;
	}

	public boolean isActive() {
		return active;
	}

	public void setActive(boolean active) {
		this.active = active;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public LocalDateTime getUpdatedAt() {
		return updatedAt;
	}
}
