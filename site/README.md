# 100K Beat Store, v1 (vitrine + admin)
Site statique (HTML/JS) + Supabase. Gratuit. Pas de paiement en v1: le bouton prix ouvre un email.
## Mise en ligne en 3 étapes
1. Supabase (supabase.com, plan Free): New project. SQL Editor: colle `schema.sql` et lance. Authentication > Users: crée ton compte admin, puis désactive les inscriptions publiques.
2. Copie Project URL + clé "anon" (Settings > API) dans `config.js`.
3. Mets ces fichiers dans un repo GitHub privé "100k-beats", puis héberge sur Netlify ou Vercel (gratuit) en le connectant au repo. `admin.html` sert à ajouter tes beats (MP3 tagués + cover).
## v2 (avec ton accord)
Paiement Stripe Checkout, livraison WAV/trackout par lien signé, contrat PDF automatique, nom de domaine.
