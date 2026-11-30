package com.contacts.rest.web;

import com.contacts.rest.dto.LoginRequest;
import com.contacts.rest.dto.RegisterRequest;
import com.contacts.rest.model.User;
import com.contacts.rest.repository.UserRepository;
import com.contacts.rest.security.JwtService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.LinkedHashMap;
import java.util.Map;
import javax.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/auth")
@Tag(name = "Authentification")
public class AuthController {

    private final UserRepository users;
    private final PasswordEncoder encoder;
    private final JwtService jwt;

    public AuthController(UserRepository users, PasswordEncoder encoder, JwtService jwt) {
        this.users = users;
        this.encoder = encoder;
        this.jwt = jwt;
    }

    @Operation(summary = "Creer un compte (201), email deja pris (409)")
    @PostMapping("/register")
    public ResponseEntity<Map<String, Object>> register(@Valid @RequestBody RegisterRequest req) {
        if (!req.getPassword().equals(req.getConfirmPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Les mots de passe ne correspondent pas");
        }
        String email = req.getEmail().trim().toLowerCase();
        if (users.existsByEmail(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet email est deja utilise");
        }
        User saved = users.save(new User(email, encoder.encode(req.getPassword())));
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("id", saved.getId());
        body.put("email", saved.getEmail());
        return ResponseEntity.status(HttpStatus.CREATED).body(body);
    }

    @Operation(summary = "Se connecter : retourne un jeton JWT (200) ou 401")
    @PostMapping("/login")
    public Map<String, Object> login(@Valid @RequestBody LoginRequest req) {
        String email = req.getEmail().trim().toLowerCase();
        User user = users.findByEmail(email)
                .filter(u -> encoder.matches(req.getPassword(), u.getPasswordHash()))
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect"));
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("token", jwt.generate(user));
        body.put("email", user.getEmail());
        body.put("expiresInMs", jwt.getExpirationMs());
        return body;
    }
}
