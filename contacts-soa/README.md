# Gestionnaire de Contacts — Flutter + API REST + service SOAP

Mini-projet **Atelier Framework Cross-Platform** avec **volet SOA** (DSI-3).
Projet n°4 de la liste : *Gestionnaire de Contacts*.

## 1. Architecture

```
 Application Flutter ──HTTP/JSON + JWT──►  API REST (Spring Boot, port 8081) ──► base H2 (fichier)
        │
        └────────HTTP POST (enveloppe SOAP)────►  Service SOAP ValidationContact (JAX-WS / GlassFish, port 8080)
```

- **Flutter** : inscription, connexion, session (jeton conserve, verifie au demarrage), deconnexion, CRUD contacts, photo, recherche, tri, appel / SMS / email.
- **API REST** (`rest-api/`) : `/auth/register`, `/auth/login`, `/contacts` (CRUD, recherche `?nom=`, tri `?tri=asc|desc`). Documentee avec **Swagger UI**. Les endpoints `/contacts` sont proteges par un **jeton JWT** (en-tete `Authorization: Bearer <token>`), le meme jeton que celui obtenu a la connexion de l'application.
- **Service SOAP** (`soap-service/`) : `ValidationContact` avec 2 operations, `validerNumero(numero)` et `validerEmail(email)`. Approche **Bottom-Up** (comme `LifeLeft` du TP2). L'application l'appelle **avant** d'enregistrer un contact.

### Regles RESTful respectees
- URI = ressource (`/contacts`, `/contacts/{id}`), verbes HTTP : GET / POST / PUT / DELETE.
- Codes : `200` lecture/modification, `201` creation (+ en-tete `Location`), `204` suppression, `400` donnees invalides, `401` jeton absent/invalide ou identifiants faux, `404` contact inconnu, `409` email deja inscrit.
- Format JSON. Chaque utilisateur ne voit que **ses** contacts.

## 2. Prerequis
- **JDK 8** (comme dans le TP1 : GlassFish 5.0.1 exige Java 8) et **Maven 3.6+**
- **GlassFish 5.0.1** (TP1)
- **Flutter SDK** + Android Studio (emulateur) ou un telephone
- Postman et SoapUI pour les tests

## 3. Lancer le service SOAP (GlassFish)
```bash
cd soap-service
mvn clean package            # lance aussi les tests JUnit -> target/contacts-soap.war
/chemin/glassfish5/bin/asadmin start-domain domain1
/chemin/glassfish5/bin/asadmin deploy --force target/contacts-soap.war
```
(ou depuis la console http://localhost:4848 > Applications > Deploy, laisser *Context Root* vide : il est fixe par `glassfish-web.xml`.)

Verifier dans le navigateur :
- http://localhost:8080/contacts-soap/ValidationContact?wsdl  (le WSDL)
- http://localhost:8080/contacts-soap/ValidationContact?Tester (testeur GlassFish, comme au TP2)

**WSDL a livrer** : `curl "http://localhost:8080/contacts-soap/ValidationContact?wsdl" -o docs/ValidationContact.wsdl`
(un WSDL de reference est deja fourni dans `docs/`).

## 4. Lancer l'API REST
```bash
cd rest-api
mvn spring-boot:run          # http://localhost:8081
mvn test                     # test d'integration du flux complet (optionnel)
```
- Swagger UI : http://localhost:8081/swagger-ui.html (bouton **Authorize** : coller le token de `/auth/login`)
- Definition OpenAPI : http://localhost:8081/v3/api-docs  (copie dans `docs/openapi.json`)
- Les donnees sont stockees dans `rest-api/data/` (H2, aucune installation). Pour utiliser MongoDB Atlas comme a l'Atelier 6, remplacer la couche `repository/` (la logique des controleurs ne change pas).

## 5. Lancer l'application Flutter
Le dossier `flutter_app/` contient `lib/` et `pubspec.yaml` (pas les dossiers de plateforme). Etapes :
```bash
flutter create contacts_app            # dans un dossier de votre choix
# copier flutter_app/lib  ->  contacts_app/lib   (remplacer)
# copier flutter_app/pubspec.yaml -> contacts_app/pubspec.yaml (remplacer)
# supprimer contacts_app/test/widget_test.dart
cd contacts_app
flutter pub get
```
Puis modifier `android/app/src/main/AndroidManifest.xml` : voir **`docs/android_manifest.md`** (INTERNET, `usesCleartextTraffic`, `queries`).

Adresses (fichier `lib/config.dart`) :
- Emulateur Android : `10.0.2.2` (deja configure) = le `localhost` du PC.
- Telephone reel : mettre l'IP du PC (ex. `192.168.1.20`), PC et telephone sur le meme Wi-Fi, et autoriser les ports 8080 et 8081 dans le pare-feu.

```bash
flutter run
```

## 6. Tests
### Postman (REST + SOAP)
Importer `docs/Contacts-SOA.postman_collection.json`, puis **Run collection** (ordre 1 → 14, puis S1 → S5). Les scripts de test verifient les codes HTTP et sauvegardent automatiquement le `token` et l'`id`.

### SoapUI (SOAP)
1. *File > New SOAP Project* > WSDL : `http://localhost:8080/contacts-soap/ValidationContact?wsdl` (ou `docs/ValidationContact.wsdl`).
2. Pour chaque operation, remplacer `?` par une valeur :
   - `validerNumero` / `numero` = `52836903` → reponse `<return>true</return>`
   - `validerNumero` / `numero` = `123` → `<return>false</return>`
   - `validerEmail` / `email` = `a@b.tn` → `true` ; `pas-un-email` → `false`
3. Ajouter une assertion *Contains* sur `<return>true</return>`, puis *File > Save project* (a ajouter dans le depot Git).

### Scenario de demonstration (bout en bout)
1. Demarrer GlassFish (SOAP) et l'API REST, lancer l'application.
2. Inscription (mots de passe differents → erreur), puis connexion (mauvais mot de passe → erreur).
3. Ajouter un contact avec le numero `123` → **refuse par le SOAP**. Avec `52836903` → enregistre.
4. Rechercher, trier, modifier, ajouter une photo, appeler / SMS / email, supprimer.
5. Deconnexion, relancer l'application : retour a la page de connexion (apres reconnexion, relancer : va directement aux contacts = session conservee).
6. Swagger UI : appeler `/contacts` sans token → `401`.

## 7. Ce qui a ete verifie avant livraison, et ce qui reste a verifier
Verifie automatiquement : les 4 tests JUnit de `ValidationLogic` (compiles en Java 8 et executes), la compilation de l'endpoint SOAP avec stubs `javax.jws`, l'absence d'erreur de syntaxe dans tout le code Java (REST + SOAP) et Dart (16 fichiers), la validite XML (WSDL, pom.xml) et JSON (OpenAPI, collection Postman), la resolution des imports Dart.

**Non execute** (pas d'acces a Maven Central ni a Flutter dans l'environnement de generation) : `mvn package`, deploiement GlassFish, demarrage Spring Boot, `flutter run`. Si une erreur apparait (version d'une dependance, etc.), copier le message complet.

## 8. Depannage
- **Port 8080 deja pris** : GlassFish utilise 8080 ; l'API REST est volontairement sur **8081**.
- **« Impossible de joindre le serveur »** dans l'app : verifier `config.dart`, que le service tourne, et `usesCleartextTraffic="true"` dans le manifeste.
- **404 sur le service SOAP** : verifier l'URL exacte `.../contacts-soap/ValidationContact` ; sinon regarder la liste des applications dans la console GlassFish (4848).
- **401 partout** : le jeton a expire (24 h) ou le secret `app.jwt.secret` a change : se reconnecter.
- **Securite (developpement)** : changer `app.jwt.secret` ; ne jamais publier de cles ou mots de passe de base de donnees dans Git.
