# language: fr
Fonctionnalité: TRS d'un poste pour un quart

  Scénario: le TRS est affiché avec sa décomposition
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et un arrêt {'pause'} du {'2026-10-06T06:00Z'} au {'2026-10-06T06:30Z'}
    Et un arrêt {'panne'} du {'2026-10-06T07:00Z'} au {'2026-10-06T08:00Z'}
    Et une déclaration de {800} pièces dont {20} rebutées au cycle de {25} secondes
    Quand je consulte la disponibilité
    Alors je vois le texte {'Disponibilité : 86,7 %'}
    Et je vois le texte {'Performance : 85,5 %'}
    Et je vois le texte {'Qualité : 97,5 %'}
    Et je vois le texte {'TRS : 72,2 %'}

  Scénario: une performance supérieure à 100 % est plafonnée et signalée
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et une déclaration de {2000} pièces dont {0} rebutées au cycle de {25} secondes
    Quand je consulte la disponibilité
    Alors je vois le texte {'Performance : 100,0 %'}
    Et je vois le texte {'Performance plafonnée à 100 %'}

  Scénario: sans pièce produite, le TRS vaut zéro
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et une déclaration de {0} pièces dont {0} rebutées au cycle de {25} secondes
    Quand je consulte la disponibilité
    Alors je vois le texte {'Qualité : 0,0 %'}
    Et je vois le texte {'TRS : 0,0 %'}

  Scénario: sans aucune déclaration, le TRS vaut zéro
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Quand je consulte la disponibilité
    Alors je vois le texte {'Performance : 0,0 %'}
    Et je vois le texte {'Qualité : 0,0 %'}
    Et je vois le texte {'TRS : 0,0 %'}

  Scénario: un quart entièrement planifié est non calculable, sans erreur
    Soit un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Et un arrêt {'pause'} du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
    Quand je consulte la disponibilité
    Alors je vois le texte {'Disponibilité : non calculable'}
    Et je vois le texte {'TRS : non calculable'}
