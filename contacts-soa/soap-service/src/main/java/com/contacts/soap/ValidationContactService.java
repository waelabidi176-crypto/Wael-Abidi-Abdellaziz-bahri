package com.contacts.soap;

import javax.jws.WebMethod;
import javax.jws.WebParam;
import javax.jws.WebService;

/**
 * Service SOAP ValidationContact (approche Bottom-Up, comme LifeLeft du TP2).
 * URL apres deploiement : http://localhost:8080/contacts-soap/ValidationContact
 * WSDL                  : http://localhost:8080/contacts-soap/ValidationContact?wsdl
 */
@WebService(serviceName = "ValidationContact", targetNamespace = "http://contacts.example.tn/")
public class ValidationContactService {

    /** Retourne true si le numero de telephone a un format valide. */
    @WebMethod
    public boolean validerNumero(@WebParam(name = "numero") String numero) {
        return ValidationLogic.numeroValide(numero);
    }

    /** Retourne true si l'adresse email a un format valide. */
    @WebMethod
    public boolean validerEmail(@WebParam(name = "email") String email) {
        return ValidationLogic.emailValide(email);
    }
}
