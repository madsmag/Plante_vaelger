# Plante Vælger på GitHub Pages med Supabase

GitHub Pages viser appen. Supabase gemmer planterne og holder styr på login.
Regn med ca. en halv time. Knappernes navne kan ændre sig lidt med tiden.
Alle filer ligger allerede i dette repository.

## Del 1: Databasen (Supabase)

1. Opret en konto på https://supabase.com, og vælg **New project**. Vælg en region i Europa, og gem databasens adgangskode et sikkert sted.
2. Åbn **SQL Editor**. Åbn filen `database.sql` her i repositoryet, kopiér det hele ind, og tryk **Run**. Nu er tabellen oprettet med 22 startplanter.
3. Åbn **Authentication → Users**, og vælg **Add user**. Opret en bruger med e-mail og adgangskode til hver, der skal kunne rette. Sæt flueben ved **Auto Confirm User**, hvis feltet vises.
4. Gå tilbage til **SQL Editor**, ret e-mailadresserne herunder, og tryk **Run**:

   ```sql
   insert into public.redaktoerer (email)
   values ('jens@eksempel.dk'), ('mette@eksempel.dk');
   ```

5. Find indstillingen **Allow new users to sign up** under Authentication, og slå den fra.
6. Find **Project URL** og **Publishable key** (i dialogen **Connect** eller under **Settings → API Keys**).
7. Åbn `config.js` her på GitHub, tryk på blyanten, sæt de to værdier ind mellem anførselstegnene, og tryk **Commit changes**.

Den offentlige nøgle (`sb_publishable_...`) må gerne kunne ses af alle. Databasen bestemmer, hvem der må rette.
En **secret** eller **service_role** nøgle må aldrig lægges i `config.js` eller på GitHub.

## Del 2: Hjemmesiden (GitHub Pages)

1. Repositoryet skal være **Public**, for at gratis GitHub kan bruge Pages. Det er det allerede.
2. Åbn **Settings → Pages**. Under **Build and deployment** sættes **Source** til **Deploy from a branch**. Vælg `main` og `/ (root)`, og tryk **Save**.
3. Vent nogle minutter. Adressen står øverst på samme side og forventes at være https://madsmag.github.io/Plante_vaelger/

## Del 3: Prøv den

1. Åbn adressen. Du bør se 22 planter.
2. Tryk **Log ind**, opret en testplante, ret den, og slet den igen.
3. Læg appen på telefonen:
   - iPhone: Åbn i Safari, tryk Del, og vælg **Føj til hjemmeskærm**.
   - Android: Åbn i Chrome, åbn menuen, og vælg **Føj til startskærm**.

## Godt at vide

- **Pause om vinteren:** Gratisprojekter hos Supabase sættes på pause efter 7 dage med lav aktivitet. Genstart ved at åbne projektet på supabase.com og trykke **Resume project**. Det kan gøres i op til 1 år efter pausen.
- **Alle kan se planterne**, hvis de kender adressen. Skriv derfor ikke private oplysninger i noterne.
- **Sikkerhedskopi:** Eksportér jævnligt tabellen `planter` som CSV fra **Table Editor**.
- **Ny redaktør:** Gentag trin 3 og 4 i del 1.
- **Fjern en redaktør:** `delete from public.redaktoerer where email = 'jens@eksempel.dk';`
- **Planter rettet i Claude-udgaven** efter at denne pakke blev lavet, følger ikke med. Brug kun én af de to udgaver fremover.

## Hvis noget driller

| Det du ser | Prøv dette |
|---|---|
| "Appen er ikke koblet til en database" | Udfyld `config.js`, gem, og vent et par minutter. |
| "Databasen svarede med en fejl" | Tjek nøgle og adresse, at `database.sql` er kørt, og at projektet ikke er på pause. |
| "Din e-mail står ikke på listen" | Kør trin 4 i del 1 med den rigtige e-mail. |
| Login afvises | Tjek adgangskoden, og at brugeren er bekræftet. |
| Siden viser fejl 404 | Tjek at `index.html` ligger øverst, og vent et par minutter. |
