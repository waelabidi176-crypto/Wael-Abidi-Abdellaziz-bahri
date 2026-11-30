package com.contacts.soap;

import java.util.regex.Pattern;

/**
 * Logique de validation pure (sans dependance JAX-WS) : facile a tester.
 */
public final class ValidationLogic {

    /** Numero tunisien : 8 chiffres, avec prefixe optionnel +216 / 00216 / 216. */
    private static final Pattern NUMERO =
            Pattern.compile("^(\\+216|00216|216)?\\d{8}$");

    private static final Pattern EMAIL =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}$");

    private ValidationLogic() {
    }

    public static boolean numeroValide(String numero) {
        if (numero == null) {
            return false;
        }
        String n = numero.replaceAll("[\\s.\\-]", "");
        return NUMERO.matcher(n).matches();
    }

    public static boolean emailValide(String email) {
        if (email == null) {
            return false;
        }
        String e = email.trim();
        return e.length() <= 254 && EMAIL.matcher(e).matches();
    }
}
