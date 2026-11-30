package com.contacts.rest.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI contactsOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("API REST - Gestionnaire de Contacts")
                        .version("1.0")
                        .description("CRUD des contacts d'un utilisateur. Les endpoints /contacts exigent "
                                + "l'en-tete Authorization: Bearer <token> (obtenu via /auth/login)."))
                .components(new Components().addSecuritySchemes("bearerAuth",
                        new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")));
    }
}
