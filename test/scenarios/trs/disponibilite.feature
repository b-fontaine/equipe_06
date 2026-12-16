# language: fr
Fonctionnalité: Disponibilité d'un poste pour un quart

  Scénario: les pauses réduisent le temps requis, les autres arrêts le temps de marche
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et un arrêt {'pause'} du {'2026-10-06T06:00Z'} au {'2026-10-06T06:30Z'}
    Et un arrêt {'panne'} du {'2026-10-06T07:00Z'} au {'2026-10-06T07:45Z'}
    Et un arrêt {'changement_serie'} du {'2026-10-06T09:00Z'} au {'2026-10-06T09:15Z'}
    Quand je consulte la disponibilité
    Alors je vois le texte {'Temps requis : 450 min'}
    Et je vois le texte {'Temps de marche : 390 min'}
    Et je vois le texte {'Disponibilité : 86,7 %'}

  # 06:00 à 14:00 à Paris, soit 04:00 à 12:00 UTC ; panne de 13:30 à 14:30 à Paris.
  Scénario: un arrêt qui dépasse la fin du quart est tronqué
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et un arrêt {'panne'} du {'2026-10-06T11:30Z'} au {'2026-10-06T12:30Z'}
    Quand je consulte la disponibilité
    Alors je vois le texte {'Temps de marche : 450 min'}
    Et je vois le texte {'Disponibilité : 93,8 %'}

  Scénario: un quart sans arrêt est entièrement disponible
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Quand je consulte la disponibilité
    Alors je vois le texte {'Disponibilité : 100,0 %'}
