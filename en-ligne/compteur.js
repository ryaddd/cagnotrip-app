// Compte les visites et les clics avec GoatCounter (gratuit, sans cookie).
// Mets ici le code choisi à l'inscription : pour https://cagnotrip.goatcounter.com, c'est "cagnotrip".
// Tant que c'est vide, ou que la page est ouverte depuis l'ordinateur, rien n'est envoyé.
const CODE_COMPTEUR = "";

function adresseCompteur(code, chemin, clic) {
  const p = new URLSearchParams({ p: chemin, t: clic ? chemin : document.title, rnd: Math.random().toString(36).slice(2, 8) });
  if (clic) p.set("e", "true");
  else if (document.referrer) p.set("r", document.referrer);
  if (navigator.webdriver) p.set("b", "153");
  return `https://${code}.goatcounter.com/count?${p}`;
}
function compte(chemin, clic) {
  const enLigne = location.protocol === "https:" && location.hostname !== "localhost";
  if (!CODE_COMPTEUR || !enLigne) { console.info("Compteur (non envoyé) :", chemin); return; }
  const url = adresseCompteur(CODE_COMPTEUR, chemin, clic);
  if (!navigator.sendBeacon || !navigator.sendBeacon(url)) new Image().src = url;
}
compte(location.pathname, false);
// "auxclick" : ouverture d'un lien avec le bouton du milieu
for (const type of ["click", "auxclick"]) document.addEventListener(type, e => {
  const el = e.composedPath()[0].closest?.("[data-clic]"); // composedPath : voit aussi les boutons du plan
  if (el && e.button !== 2) compte(el.dataset.clic, true);
});
