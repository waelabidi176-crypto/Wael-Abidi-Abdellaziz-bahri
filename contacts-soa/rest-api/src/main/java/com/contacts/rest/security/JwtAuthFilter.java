package com.contacts.rest.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import java.io.IOException;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Protege tous les endpoints /contacts : en-tete Authorization: Bearer <jeton>. */
@Component
public class JwtAuthFilter extends OncePerRequestFilter {

    public static final String USER_ID = "userId";

    private final JwtService jwtService;

    public JwtAuthFilter(JwtService jwtService) {
        this.jwtService = jwtService;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getServletPath();
        return !(path.equals("/contacts") || path.startsWith("/contacts/"));
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            unauthorized(response, "Jeton manquant : en-tete Authorization: Bearer <token> requis");
            return;
        }
        Long userId;
        try {
            Claims claims = jwtService.parse(header.substring(7).trim());
            userId = ((Number) claims.get("uid")).longValue();
        } catch (JwtException | IllegalArgumentException | NullPointerException e) {
            unauthorized(response, "Jeton invalide ou expire");
            return;
        }
        request.setAttribute(USER_ID, userId);
        chain.doFilter(request, response);
    }

    private void unauthorized(HttpServletResponse response, String message) throws IOException {
        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"status\":401,\"error\":\"Unauthorized\",\"message\":\"" + message + "\"}");
    }
}
