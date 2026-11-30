# Modifications de `android/app/src/main/AndroidManifest.xml`

Apres avoir cree le projet Flutter (voir README), ouvrir ce fichier et ajouter :

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- 1) Acces reseau (juste avant <application>) -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- 2) Autoriser HTTP (sans HTTPS) vers l'API REST et GlassFish en developpement -->
    <application
        android:usesCleartextTraffic="true"
        ... (le reste ne change pas) >
        ...
    </application>

    <!-- 3) Appels / SMS / Email (url_launcher). Un bloc <queries> existe deja : y AJOUTER ces <intent> -->
    <queries>
        <intent>
            <action android:name="android.intent.action.DIAL"/>
            <data android:scheme="tel"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.SENDTO"/>
            <data android:scheme="sms"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.SENDTO"/>
            <data android:scheme="mailto"/>
        </intent>
    </queries>
</manifest>
```
