package com.contacts.rest.repository;

import com.contacts.rest.model.Contact;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ContactRepository extends JpaRepository<Contact, Long> {

    @Query("select c from Contact c where c.ownerId = :ownerId and "
            + "(lower(c.nom) like lower(concat('%', :q, '%')) "
            + "or lower(c.prenom) like lower(concat('%', :q, '%')))")
    List<Contact> search(@Param("ownerId") Long ownerId, @Param("q") String q, Sort sort);

    Optional<Contact> findByIdAndOwnerId(Long id, Long ownerId);
}
