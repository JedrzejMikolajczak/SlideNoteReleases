# SlideNote: wydania

Tu są gotowe do pobrania wersje aplikacji **SlideNote** (notatnik do wykładów z importem prezentacji PDF). Kod źródłowy nie jest publiczny.

## macOS

Wklej w Terminalu:

```bash
curl -fsSL https://raw.githubusercontent.com/JedrzejMikolajczak/SlideNoteReleases/main/install.sh | bash
```

Skrypt pobiera najnowszą wersję dla Twojego procesora (Apple Silicon lub Intel), instaluje ją w `/Applications` i uruchamia. To samo polecenie służy do aktualizacji, a aplikacja sama poinformuje, gdy będzie nowa wersja.

Aplikacja nie jest podpisana certyfikatem Apple, dlatego instalacja skryptem jest najprostsza: pobranie przez `curl` nie ustawia flagi kwarantanny i system nie blokuje uruchomienia. Jeśli wolisz pobrać plik `.dmg` ręcznie z [najnowszego wydania](../../releases/latest), po pierwszym uruchomieniu wejdź w Ustawienia systemowe, Prywatność i ochrona i kliknij „Otwórz mimo to”.

Skrypt jest krótki i jawny, możesz go przeczytać przed uruchomieniem: [`install.sh`](install.sh).

## Windows

Pobierz `SlideNote-Setup-<wersja>.exe` z [najnowszego wydania](../../releases/latest) i uruchom. Jeśli Windows wyświetli ostrzeżenie SmartScreen (aplikacja nie jest podpisana), kliknij „Więcej informacji”, a potem „Uruchom mimo to”.

## Aktualizacje

Przy starcie aplikacja sprawdza, czy to repozytorium ma nowsze wydanie, i pokazuje baner z poleceniem aktualizacji.
