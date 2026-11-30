package com.contacts.rest;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@TestPropertySource(properties = "spring.datasource.url=jdbc:h2:mem:testdb")
class ContactsFlowTest {

    @Autowired
    private MockMvc mvc;

    @Test
    void fluxComplet() throws Exception {
        String email = "test" + System.nanoTime() + "@mail.com";
        String creds = "{\"email\":\"" + email + "\",\"password\":\"secret1\",\"confirmPassword\":\"secret1\"}";

        mvc.perform(post("/auth/register").contentType(MediaType.APPLICATION_JSON).content(creds))
                .andExpect(status().isCreated());
        mvc.perform(post("/auth/register").contentType(MediaType.APPLICATION_JSON).content(creds))
                .andExpect(status().isConflict());
        mvc.perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON)
                .content("{\"email\":\"" + email + "\",\"password\":\"faux\"}"))
                .andExpect(status().isUnauthorized());

        String login = mvc.perform(post("/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"" + email + "\",\"password\":\"secret1\"}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        String auth = "Bearer " + JsonPath.<String>read(login, "$.token");

        mvc.perform(get("/contacts")).andExpect(status().isUnauthorized());

        String contact = "{\"nom\":\"Ben Ali\",\"prenom\":\"Ahmed\",\"telephone\":\"52836903\",\"email\":\"a@b.tn\"}";
        String created = mvc.perform(post("/contacts").header("Authorization", auth)
                        .contentType(MediaType.APPLICATION_JSON).content(contact))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        Integer id = JsonPath.read(created, "$.id");

        mvc.perform(post("/contacts").header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"nom\":\"\",\"prenom\":\"X\",\"telephone\":\"52836903\"}"))
                .andExpect(status().isBadRequest());

        mvc.perform(get("/contacts?nom=ali&tri=desc").header("Authorization", auth))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1));

        mvc.perform(put("/contacts/" + id).header("Authorization", auth)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"nom\":\"Ben Salah\",\"prenom\":\"Ahmed\",\"telephone\":\"52836903\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.nom").value("Ben Salah"));

        mvc.perform(delete("/contacts/" + id).header("Authorization", auth))
                .andExpect(status().isNoContent());
        mvc.perform(get("/contacts/" + id).header("Authorization", auth))
                .andExpect(status().isNotFound());
    }
}
