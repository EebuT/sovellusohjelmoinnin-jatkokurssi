# Sääkortti

Harjoitustyö (viikot 8–10). Flutter-sääsovellus, joka jatkaa viikkojen 6–7 Sääkortti-sovellusta.

- Haku kaupungin nimellä tai laitteen sijainnilla (OpenWeather Current Weather API)
- 5 päivän ennuste (OpenWeather 5 day / 3 hour forecast, ryhmitelty päivittäin)
- Suosikkikaupungit ja viimeksi haettu kaupunki tallennetaan laitteelle (shared_preferences)
- Celsius/Fahrenheit-valinta, Wikipedia-linkki (url_launcher)
- Loading-, virhe- ja tyhjät tilat

## Ajaminen

API-avain luetaan tiedostosta `env.json`, joka ei ole Gitissä:

```
cp env.example.json env.json   # lisää oma OpenWeather-avain
flutter pub get
flutter run --dart-define-from-file=env.json
```

Ilman avainta sovellus käynnistyy ja näyttää virheilmoituksen.
