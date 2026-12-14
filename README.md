# Bot-Server-verlassen

Ein kleines PowerShell-Skript, mit dem ein Discord-Bot alle Server verlässt, auf denen er gerade ist.

Ich hab das gebaut, weil ich beim Testen meiner Bots ständig auf irgendwelchen Test-Servern rumhing und die nicht alle einzeln rauswerfen wollte. Token rein, Enter, fertig.

## Features

- Fragt nur nach dem Bot-Token – sonst muss nichts eingestellt werden
- Token wird bei der Eingabe nicht angezeigt (nur `*`)
- Prüft vorher, ob der Token gültig ist und wirklich zu einem Bot gehört
- Funktioniert auch bei mehr als 200 Servern
- Wartet automatisch, wenn Discord ein Rate-Limit schickt
- Zeigt am Ende an, wie viele Server verlassen wurden und wie viele noch übrig sind
- Danach kann man direkt den nächsten Bot-Token eingeben

## Voraussetzungen

- Windows mit PowerShell (5.1 oder neuer)
- Ein **Bot-Token** aus dem [Discord Developer Portal](https://discord.com/developers/applications)

## Benutzung

**Variante 1:** Rechtsklick auf `Bot-Server-verlassen.ps1` → **„Mit PowerShell ausführen"**

**Variante 2:** In PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\Bot-Server-verlassen.ps1
```

Dann einfach den Token einfügen:

```
TOKEN : ****************************
Angemeldet als Bot: MeinBot
Der Bot ist auf 3 Server(n). Verlasse alle ...
Verlassen: Test Server 1
Verlassen: Test Server 2
Verlassen: Test Server 3

==============================
 3 von 3 Server(n) verlassen
==============================
Noch auf Servern: 0

Nochmal? (j/n)
```

Bei `j` kommt wieder die Token-Abfrage, bei `n` ist Schluss.

## Gut zu wissen

- **Nur für Bot-Tokens.** Mit einem normalen Benutzer-Token funktioniert das Skript absichtlich nicht – Benutzer-Accounts per Skript zu steuern ist gegen die Discord-Regeln.
- **Server, die dem Bot gehören, kann er nicht verlassen.** Discord gibt dann einen Fehler zurück. Das Skript zeigt vorher eine Warnung an. In dem Fall muss der Server entweder gelöscht oder an jemand anderen übertragen werden.
- **Token niemals teilen** und nicht mit ins Repo hochladen. Wer den Token hat, hat volle Kontrolle über den Bot. Falls er doch mal irgendwo landet: im Developer Portal unter *Bot → Reset Token* sofort einen neuen erstellen.

## Haftungsausschluss

**Dieses Skript ist rein für Testzwecke an den eigenen Bots gedacht, die dieses Format nutzen.**

Es wird ohne jede Gewährleistung bereitgestellt. Die Nutzung erfolgt auf eigene Verantwortung und auf eigenes Risiko. Der Autor übernimmt keine Haftung für Schäden, Datenverluste oder Folgen, die aus der Nutzung oder dem Missbrauch dieses Skripts entstehen.

Jede missbräuchliche Verwendung – etwa mit fremden Tokens oder zum Stören fremder Server – ist nicht gestattet und liegt allein in der Verantwortung des Nutzers. Mit der Nutzung dieses Skripts stimmst du diesen Bedingungen und den Discord-Nutzungsbedingungen zu.

## Lizenz

MIT – siehe [LICENSE](LICENSE). Kurz gesagt: mach damit, was du willst, aber ohne Gewähr und ohne Haftung des Autors.
