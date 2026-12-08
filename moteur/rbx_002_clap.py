"""Épisode Roblox n°2 : les CLAP la nuit (chute : l'homme disparu dans l'armoire). Voix Victoria."""
LINES = [
    "Dans ma ville, applaudir est interdit. Pourtant, chaque soir, juste au moment où je m'endors, j'entends toujours la même chose.",
    "Clap. Clap. Clap. Clap.",
    "C'est impossible. Ici, personne n'applaudit. Ni aux anniversaires, ni aux mariages, même pas à la fin d'un film.",
    "Le dernier à l'avoir fait a disparu il y a sept ans. Personne ne l'a jamais revu.",
    "Alors à minuit, j'ai pris ma lampe torche. J'ai fouillé chaque rue, chaque jardin. Rien.",
    "Et là, je l'ai entendu. Clap. J'ai suivi le bruit. Plus près, encore plus près. Ça venait de chez moi.",
    "Ça venait d'en haut. Plus j'approchais de la chambre de papa et maman, plus c'était fort.",
    "J'ai frappé. Silence. Puis maman a dit : c'est le lave-vaisselle, ma chérie. Retourne te coucher.",
    "On n'a pas de lave-vaisselle. Alors j'ai ouvert la porte.",
    "Dans l'armoire, il y avait le monsieur disparu. Ça fait sept ans qu'il vit là. Il applaudit papa quand il éteint la lumière.",
    "Et il paie son loyer en bravos.",
]
VDUR = [7.889, 3.239, 7.393, 4.754, 5.956, 7.314, 4.989, 6.766, 3.396, 6.609, 2.351]
SCENE_DUR = [8.5, 4.4, 8.0, 5.4, 6.6, 7.9, 5.6, 7.4, 4.2, 7.6, 4.9]
HOOK = "Dans ma ville, applaudir est interdit…"
_S = [sum(SCENE_DUR[:i]) for i in range(len(SCENE_DUR))]
# (début, fin, texte, x, y) en coordonnées 1080x1920
BUBBLES = [
    (_S[1] + 0.3, _S[1] + 1.1, "CLAP !", 300, 560),
    (_S[1] + 1.0, _S[1] + 1.8, "CLAP !", 780, 700),
    (_S[1] + 1.7, _S[1] + 2.5, "CLAP !", 330, 840),
    (_S[1] + 2.4, _S[1] + 3.6, "CLAP !", 760, 520),
    (_S[5] + 0.6, _S[5] + 1.8, "CLAP !", 540, 560),
    (_S[6] + 1.5, _S[6] + 3.0, "CLAP ! CLAP !", 540, 520),
    (_S[7] + 4.8, _S[7] + 6.6, "Papa ? Maman ?", 540, 520),
    (_S[9] + 1.0, _S[9] + 3.3, "Euh…", 540, 520),
    (_S[9] + 3.6, _S[9] + 7.4, "CLAP CLAP CLAP !", 540, 500),
    (_S[10] + 0.3, _S[10] + 3.4, "BRAVO ! BRAVO !", 540, 480),
]
