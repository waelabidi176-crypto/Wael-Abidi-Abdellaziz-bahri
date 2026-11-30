package com.contacts.soap;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class ValidationLogicTest {

    @Test
    public void numerosValides() {
        assertTrue(ValidationLogic.numeroValide("52836903"));
        assertTrue(ValidationLogic.numeroValide("+21652836903"));
        assertTrue(ValidationLogic.numeroValide("00216 52 836 903"));
        assertTrue(ValidationLogic.numeroValide("52-836-903"));
        assertTrue(ValidationLogic.numeroValide("12345678"));
    }

    @Test
    public void numerosInvalides() {
        assertFalse(ValidationLogic.numeroValide(null));
        assertFalse(ValidationLogic.numeroValide(""));
        assertFalse(ValidationLogic.numeroValide("1234567"));
        assertFalse(ValidationLogic.numeroValide("123456789"));
        assertFalse(ValidationLogic.numeroValide("abcdefgh"));
        assertFalse(ValidationLogic.numeroValide("+3365283690"));
    }

    @Test
    public void emailsValides() {
        assertTrue(ValidationLogic.emailValide("firas.saafi96@gmail.com"));
        assertTrue(ValidationLogic.emailValide("a@b.tn"));
        assertTrue(ValidationLogic.emailValide("  user+tag@mail.univ.tn "));
    }

    @Test
    public void emailsInvalides() {
        assertFalse(ValidationLogic.emailValide(null));
        assertFalse(ValidationLogic.emailValide(""));
        assertFalse(ValidationLogic.emailValide("sans-arobase.com"));
        assertFalse(ValidationLogic.emailValide("a@b"));
        assertFalse(ValidationLogic.emailValide("a@.com"));
        assertFalse(ValidationLogic.emailValide("a b@c.com"));
    }
}
