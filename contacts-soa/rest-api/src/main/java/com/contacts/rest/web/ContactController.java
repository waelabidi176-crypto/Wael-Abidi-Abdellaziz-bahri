package com.contacts.rest.web;

import com.contacts.rest.dto.ContactRequest;
import com.contacts.rest.model.Contact;
import com.contacts.rest.repository.ContactRepository;
import com.contacts.rest.security.JwtAuthFilter;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.net.URI;
import java.util.List;
import javax.validation.Valid;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/contacts")
@Tag(name = "Contacts")
@SecurityRequirement(name = "bearerAuth")
public class ContactController {

    private final ContactRepository contacts;

    public ContactController(ContactRepository contacts) {
        this.contacts = contacts;
    }

    @Operation(summary = "Lister mes contacts (recherche ?nom=... et tri ?tri=asc|desc par nom)")
    @GetMapping
    public List<Contact> list(
            @Parameter(hidden = true) @RequestAttribute(JwtAuthFilter.USER_ID) Long userId,
            @RequestParam(defaultValue = "") String nom,
            @RequestParam(defaultValue = "asc") String tri) {
        Sort.Direction direction;
        if ("asc".equalsIgnoreCase(tri)) {
            direction = Sort.Direction.ASC;
        } else if ("desc".equalsIgnoreCase(tri)) {
            direction = Sort.Direction.DESC;
        } else {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Parametre tri invalide : utiliser asc ou desc");
        }
        Sort sort = Sort.by(new Sort.Order(direction, "nom").ignoreCase());
        return contacts.search(userId, nom.trim(), sort);
    }

    @Operation(summary = "Lire un contact (200) ou 404")
    @GetMapping("/{id}")
    public Contact get(@Parameter(hidden = true) @RequestAttribute(JwtAuthFilter.USER_ID) Long userId,
                       @PathVariable Long id) {
        return find(userId, id);
    }

    @Operation(summary = "Creer un contact (201)")
    @PostMapping
    public ResponseEntity<Contact> create(
            @Parameter(hidden = true) @RequestAttribute(JwtAuthFilter.USER_ID) Long userId,
            @Valid @RequestBody ContactRequest req) {
        Contact c = new Contact();
        c.setOwnerId(userId);
        apply(c, req);
        Contact saved = contacts.save(c);
        return ResponseEntity.created(URI.create("/contacts/" + saved.getId())).body(saved);
    }

    @Operation(summary = "Modifier un contact (200) ou 404")
    @PutMapping("/{id}")
    public Contact update(@Parameter(hidden = true) @RequestAttribute(JwtAuthFilter.USER_ID) Long userId,
                          @PathVariable Long id,
                          @Valid @RequestBody ContactRequest req) {
        Contact c = find(userId, id);
        apply(c, req);
        return contacts.save(c);
    }

    @Operation(summary = "Supprimer un contact (204) ou 404")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @Parameter(hidden = true) @RequestAttribute(JwtAuthFilter.USER_ID) Long userId,
            @PathVariable Long id) {
        contacts.delete(find(userId, id));
        return ResponseEntity.noContent().build();
    }

    private Contact find(Long userId, Long id) {
        return contacts.findByIdAndOwnerId(id, userId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Contact introuvable"));
    }

    private void apply(Contact c, ContactRequest req) {
        c.setNom(req.getNom().trim());
        c.setPrenom(req.getPrenom().trim());
        c.setTelephone(req.getTelephone().trim());
        String email = req.getEmail();
        c.setEmail(email == null || email.trim().isEmpty() ? null : email.trim());
        c.setPhoto(req.getPhoto() == null || req.getPhoto().isEmpty() ? null : req.getPhoto());
    }
}
