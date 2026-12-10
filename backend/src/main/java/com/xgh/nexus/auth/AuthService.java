package com.xgh.nexus.auth;

import java.util.Locale;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.xgh.nexus.auth.AuthDtos.LoginRequest;
import com.xgh.nexus.auth.AuthDtos.LoginResponse;
import com.xgh.nexus.auth.AuthDtos.LoginUser;
import com.xgh.nexus.auth.AuthDtos.MeResponse;
import com.xgh.nexus.common.dto.IdName;
import com.xgh.nexus.common.error.ApiException;
import com.xgh.nexus.common.error.ErrorCode;
import com.xgh.nexus.people.User;
import com.xgh.nexus.people.UserRepository;

@Service
public class AuthService {

	private final UserRepository users;
	private final PasswordEncoder passwordEncoder;
	private final JwtService jwtService;

	/**
	 * Hash usado quando o e-mail não existe, para o login levar o mesmo tempo nos dois casos
	 * e não revelar quais e-mails estão cadastrados.
	 */
	private final String dummyHash;

	public AuthService(UserRepository users, PasswordEncoder passwordEncoder, JwtService jwtService) {
		this.users = users;
		this.passwordEncoder = passwordEncoder;
		this.jwtService = jwtService;
		this.dummyHash = passwordEncoder.encode("nexus-dummy-password");
	}

	/**
	 * E-mail inexistente, senha errada ou pessoa inativa (RN02): sempre o mesmo 401 INVALID_CREDENTIALS.
	 */
	@Transactional(readOnly = true)
	public LoginResponse login(LoginRequest request) {
		String email = request.email().toLowerCase(Locale.ROOT);
		User user = users.findByEmail(email).orElse(null);

		boolean passwordMatches = passwordEncoder.matches(request.password(),
				user != null ? user.getPasswordHash() : dummyHash);
		if (user == null || !passwordMatches || !user.isActive()) {
			throw new ApiException(ErrorCode.INVALID_CREDENTIALS);
		}

		return new LoginResponse(jwtService.issue(user), "Bearer", jwtService.expiresInSeconds(),
				new LoginUser(user.getId(), user.getName(), user.getEmail(), user.getRole()));
	}

	@Transactional(readOnly = true)
	public MeResponse me(Long userId) {
		User user = users.findById(userId).orElseThrow(() -> new ApiException(ErrorCode.UNAUTHORIZED));
		User manager = user.getManager();
		return new MeResponse(
				user.getId(),
				user.getName(),
				user.getEmail(),
				user.getRole(),
				user.initials(),
				new IdName(user.getPosition().getId(), user.getPosition().getName()),
				new IdName(user.getUnit().getId(), user.getUnit().getName()),
				user.teamsById().stream().map(team -> new IdName(team.getId(), team.getName())).toList(),
				manager == null ? null : new IdName(manager.getId(), manager.getName()));
	}
}
