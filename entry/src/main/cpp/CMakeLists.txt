cmake_minimum_required(VERSION 3.10)
project(libentry)

# ➡️ Korrektur des Dateipfades: Nur der Dateiname, wenn die Datei direkt in diesem Ordner liegt.
set(SOURCE_FILES
    napi_init.cpp
)

# Erstellen der Shared Library (der Name MUSS "libentry" sein!)
add_library(libentry SHARED ${SOURCE_FILES})

# 🚨 KORREKTUR: Verknüpfung der notwendigen NDK-Bibliotheken. 🚨
target_link_libraries(libentry
    PUBLIC
    -lhilog     # Für Logging
    -ace_napi   # Liefert NAPI-Funktionen und sollte NAPI_CALL auflösen
)

target_compile_options(libentry PUBLIC -fvisibility=hidden)