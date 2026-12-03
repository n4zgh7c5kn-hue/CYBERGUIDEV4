-- CYBER GUIDE V4 — contenu initial. À exécuter APRÈS 20261101000000_cyberguide_v4_init.sql (une seule fois).
-- Contenu en français uniquement (is_complete = true seulement pour 'fr'). Pour en ajouter : admin > courses.

create function pg_temp.sc(p_cat text, p_slug text, p_lvl public.course_level, p_min int, p_title text, p_sum text, p_ch text[])
returns void language plpgsql as $$
declare cid uuid;
begin
  insert into public.courses (slug, category_id, level, reading_minutes, status, published_at)
  select p_slug, id, p_lvl, p_min, 'published', now() from public.categories where categories.slug = p_cat returning id into cid;
  if cid is null then raise exception 'catégorie inconnue : %', p_cat; end if;
  insert into public.course_translations (course_id, locale, title, summary, is_complete) values (cid, 'fr', p_title, p_sum, true);
  for i in 1..array_length(p_ch, 1) by 2 loop
    insert into public.course_chapters (course_id, position, title, body)
    values (cid, (i + 1) / 2, jsonb_build_object('fr', p_ch[i]), jsonb_build_object('fr', p_ch[i + 1]));
  end loop;
end $$;

create function pg_temp.g(p_slug text, p_term text, p_cat text, p_meaning text, p_expl text, p_ex text, p_rel text[])
returns void language sql as $$
  insert into public.glossary_terms (slug, term, category_id, content, related)
  values (p_slug, p_term, (select c.id from public.categories c where c.slug = p_cat),
          jsonb_build_object('fr', jsonb_build_object('meaning', p_meaning, 'explanation', p_expl, 'example', p_ex)), p_rel) $$;

select pg_temp.sc('informatique-generale','fonctionnement-ordinateur','beginner',4,$$Comment fonctionne un ordinateur$$,$$CPU, mémoire, stockage et démarrage.$$, array[
$$Les composants essentiels$$,$$- **CPU** : exécute les instructions (le GPU est spécialisé dans le calcul parallèle).
- **RAM** : mémoire de travail rapide, mais volatile.
- **SSD/HDD** : stockage durable ; le SSD n'a aucune pièce mobile.
- **Carte mère** : relie tous les composants.$$,
$$Du bouton d'alimentation au système$$,$$1. Le firmware (**BIOS** ou **UEFI**) teste le matériel.
2. Il lance le **bootloader** stocké sur le disque.
3. Celui-ci charge le **kernel** de l'OS, qui démarre ensuite les services.$$]);

select pg_temp.sc('systemes-exploitation','role-systeme-exploitation','beginner',4,$$Le rôle d'un système d'exploitation$$,$$Kernel, processus, mémoire et permissions.$$, array[
$$Kernel et espace utilisateur$$,$$Le **kernel** contrôle le matériel avec tous les droits. Les applications tournent en **espace utilisateur**, avec des droits limités, et demandent des services au noyau par des **appels système**. Cette séparation protège le système d'une application défaillante.$$,
$$Processus, mémoire et permissions$$,$$Un **processus** est un programme en cours d'exécution avec sa mémoire isolée. L'OS partage le CPU entre eux et contrôle l'accès aux fichiers par des **permissions**. Une **machine virtuelle** émule un ordinateur entier ; un **conteneur** isole une application en partageant le noyau de l'hôte.$$]);

select pg_temp.sc('linux','linux-premiers-pas','beginner',5,$$Linux : premiers pas$$,$$Distributions, arborescence, commandes et droits.$$, array[
$$Noyau, distributions et arborescence$$,$$**Linux** est un noyau ; une **distribution** (Debian, Ubuntu, Fedora, Arch, Kali…) l'assemble avec des outils et un gestionnaire de paquets. Tout part de `/` : `/home` (utilisateurs), `/etc` (configuration), `/var` (journaux), `/usr` (programmes).$$,
$$Commandes et permissions$$,$$```
pwd         # où suis-je ?
ls -l       # lister avec les droits
cd /etc     # changer de dossier
chmod 644 f # rw-r--r--
```
Les droits r (4), w (2), x (1) valent pour le propriétaire, le groupe et les autres : `644` = rw-r--r--. Entraîne-toi dans l'outil Terminal du site.$$]);

select pg_temp.sc('reseaux','bases-des-reseaux','beginner',5,$$Les bases des réseaux$$,$$IP, masque, DNS, TCP, UDP et ports.$$, array[
$$Adresses, masque et passerelle$$,$$Chaque appareil a une **adresse IP**. Le **masque** (ex. `/24`) indique la partie réseau. La **passerelle** (le routeur) relie le réseau local à Internet. Le **DHCP** distribue les adresses ; le **DNS** traduit `www.example.com` en adresse IP. Essaie le calculateur de sous-réseaux.$$,
$$TCP, UDP et ports$$,$$**TCP** ouvre une connexion fiable (SYN, SYN-ACK, ACK) et garantit l'ordre ; **UDP** envoie sans connexion, plus léger. Un **port** identifie un service : 80 (HTTP), 443 (HTTPS), 22 (SSH), 53 (DNS). Le modèle **OSI** décrit ces échanges en 7 couches.$$]);

select pg_temp.sc('programmation','logique-programmation','beginner',5,$$Logique de programmation$$,$$Variables, conditions, boucles, fonctions.$$, array[
$$Variables, conditions, boucles$$,$$```
age = 17
if age >= 18:
    print("majeur")
else:
    print("mineur")
for i in range(3):
    print(i)  # 0, 1, 2
```
Une **variable** stocke une valeur, une **condition** choisit une branche, une **boucle** répète des instructions.$$,
$$Fonctions, listes et débogage$$,$$Une **fonction** regroupe du code réutilisable ; une **liste** garde des valeurs ordonnées ; un **dictionnaire** associe des clés à des valeurs. Pour **déboguer** : lis l'erreur en entier, isole le problème, affiche des valeurs intermédiaires, corrige une seule chose à la fois.$$]);

select pg_temp.sc('cybersecurite','fondamentaux-cybersecurite','beginner',5,$$Fondamentaux de la cybersécurité$$,$$Triade CIA, authentification, hachage, MFA.$$, array[
$$La triade CIA$$,$$- **Confidentialité** : seules les personnes autorisées accèdent à l'information.
- **Intégrité** : elle n'est pas modifiée sans contrôle.
- **Disponibilité** : le service reste accessible.

L'**authentification** prouve qui tu es ; l'**autorisation** décide de ce que tu peux faire.$$,
$$Hachage, chiffrement et mots de passe$$,$$Le **chiffrement** est réversible avec la clé ; le **hachage** (SHA-256) est à sens unique. Les mots de passe se stockent hachés avec un **sel** et un algorithme dédié (bcrypt, Argon2). Active la **MFA**, utilise un gestionnaire de mots de passe et applique les mises à jour de sécurité.$$]);

select pg_temp.sc('pentest','intro-test-intrusion','beginner',5,$$Introduction au test d'intrusion éthique$$,$$Cadre légal, méthode et OWASP Top 10 côté défense.$$, array[
$$Cadre légal et méthodologie$$,$$Un test d'intrusion se fait **uniquement avec une autorisation écrite** et un périmètre défini ; sinon c'est illégal. Méthode : reconnaissance, cartographie, énumération, analyse des vulnérabilités, validation, **rapport** et remédiation. Entraîne-toi seulement dans des laboratoires locaux ou des plateformes prévues pour cela.$$,
$$OWASP Top 10 : comprendre pour défendre$$,$$L'**OWASP Top 10** liste les risques majeurs des applications web : contrôle d'accès défaillant, défaillances cryptographiques, **injection** (SQL, XSS), mauvaise configuration… Contre l'injection SQL, on utilise des **requêtes paramétrées** qui séparent le code SQL des données saisies, et on valide les entrées.$$]);

select pg_temp.sc('osint','intro-osint','beginner',4,$$Introduction à l'OSINT$$,$$Méthode, sources ouvertes, éthique et vie privée.$$, array[
$$Méthodologie$$,$$L'**OSINT** exploite des sources ouvertes et légales : moteurs de recherche, registres publics, **WHOIS**, DNS public. Démarche : 1. définir la question, 2. collecter, 3. **recouper** les sources, 4. analyser, 5. documenter.$$,
$$Éthique et vie privée$$,$$Une information publique n'autorise pas tous les usages : respecte la loi (RGPD en Europe) et évite le profilage de particuliers. Les fichiers contiennent des **métadonnées** (l'EXIF d'une photo peut indiquer l'appareil, la date, parfois la position) : nettoie-les avant de publier tes images.$$]);

select pg_temp.sc('bases-de-donnees','sql-bases-relationnelles','beginner',5,$$SQL et bases relationnelles$$,$$Tables, clés, SELECT, JOIN et transactions.$$, array[
$$Tables, clés et SELECT$$,$$Une base relationnelle range les données en **tables**. Une **clé primaire** identifie chaque ligne ; une **clé étrangère** référence une autre table.
```
SELECT nom, ville FROM clients WHERE ville = 'Lyon' ORDER BY nom;
```$$,
$$JOIN, modifications et transactions$$,$$```
SELECT c.nom, o.total
FROM clients c JOIN commandes o ON o.client_id = c.id;
```
`INSERT`, `UPDATE` et `DELETE` modifient les données (toujours avec `WHERE` pour les deux derniers). Une **transaction** regroupe des opérations : tout réussit ou rien n'est appliqué (**ACID**).$$]);

select pg_temp.sc('web-internet','fonctionnement-du-web','beginner',5,$$Comment fonctionne le Web$$,$$HTTP, codes de statut, HTTPS, cookies.$$, array[
$$Requête et réponse HTTP$$,$$Le navigateur résout le nom via le **DNS**, puis envoie une requête : méthode (`GET`, `POST`…), URL, en-têtes. Le serveur répond avec un **code de statut** (200 OK, 301 redirection, 404 introuvable, 500 erreur serveur) et un contenu.$$,
$$HTTPS, cookies et sessions$$,$$**HTTPS** = HTTP protégé par **TLS** : chiffrement et identité du serveur vérifiée par certificat. HTTP n'a pas de mémoire : les **cookies** et **sessions** reconnaissent l'utilisateur. Un cookie de session doit porter les attributs `Secure` et `HttpOnly`.$$]);

select pg_temp.sc('cloud-devops','cloud-devops-essentiel','beginner',5,$$Cloud et DevOps : l'essentiel$$,$$IaaS/PaaS/SaaS, conteneurs, CI/CD, secrets.$$, array[
$$IaaS, PaaS, SaaS$$,$$- **IaaS** : tu loues l'infrastructure (machines virtuelles, réseau).
- **PaaS** : tu déploies ton code, la plateforme gère le reste.
- **SaaS** : tu utilises un logiciel prêt à l'emploi.

Plus on monte, moins on gère de couches, et moins on les contrôle.$$,
$$Conteneurs, CI/CD et secrets$$,$$Un **conteneur** (Docker) empaquette une application et ses dépendances. La **CI/CD** automatise tests et déploiement à chaque `git push`. Les **secrets** (clés d'API, mots de passe) vont dans des variables d'environnement, jamais dans le dépôt Git ni dans le code envoyé au navigateur.$$]);

select pg_temp.sc('intelligence-artificielle','comprendre-ia-llm','beginner',5,$$Comprendre l'IA et les LLM$$,$$Machine learning, tokens, RAG et limites.$$, array[
$$Machine learning et deep learning$$,$$Le **machine learning** apprend des règles à partir d'exemples. Le **deep learning** utilise des **réseaux de neurones** à plusieurs couches. Deux phases : l'**entraînement** (ajuster le modèle sur des données) puis l'**inférence** (l'utiliser).$$,
$$LLM, RAG et limites$$,$$Un **LLM** découpe le texte en **tokens** et prédit la suite la plus probable ; les **embeddings** représentent le sens par des vecteurs. Le **RAG** ajoute au prompt des documents retrouvés. Limites : **hallucinations**, biais, connaissances datées. Risques : **injection de prompt** et fuite de données personnelles.$$]);

select pg_temp.sc('securite-mobile','securite-android-ios','beginner',4,$$Sécurité Android et iOS$$,$$Sandbox, permissions, chiffrement, mises à jour.$$, array[
$$Sandbox et permissions$$,$$Sur Android comme sur iOS, chaque application tourne dans un **bac à sable** : elle ne lit pas les données des autres. Elle doit demander des **permissions** (caméra, localisation, contacts) que tu peux refuser ou limiter.$$,
$$Données et mises à jour$$,$$Les appareils récents **chiffrent le stockage**. Pour te protéger : installe les mises à jour, utilise les boutiques officielles, verrouille l'écran, coupe le Bluetooth inutilisé et méfie-toi des Wi-Fi publics et des liens reçus par SMS.$$]);

select pg_temp.sc('informatique-avancee','processeurs-memoire-virtuelle','intermediate',6,$$Processeurs et mémoire virtuelle$$,$$ISA, caches, pagination et protections mémoire.$$, array[
$$Architecture d'un processeur$$,$$Un processeur exécute un **jeu d'instructions** : **x86-64** sur la plupart des PC, **ARM** sur les mobiles et de nombreux Mac. Il s'appuie sur des **registres**, un **pipeline** et des **caches** L1/L2/L3 qui masquent la lenteur de la RAM. L'**assembleur** est la forme lisible des instructions machine produites par le compilateur.$$,
$$Mémoire virtuelle et protections$$,$$Chaque processus voit un espace d'adressage **virtuel** que la **MMU** traduit en adresses physiques par **pages**. Cela isole les processus. Des protections limitent l'exploitation des bugs mémoire : pages **non exécutables** (NX) et **ASLR**. Les langages à mémoire sûre, comme Rust, réduisent ces bugs à la source.$$]);

select pg_temp.sc('metiers-certifications','metiers-cybersecurite','beginner',5,$$Métiers et parcours en cybersécurité$$,$$Panorama des métiers, des études et des certifications.$$, array[
$$Les métiers$$,$$- **Analyste SOC** : surveille les alertes et réagit aux incidents.
- **Pentester** : teste la sécurité avec autorisation.
- **Administrateur systèmes/réseaux** : exploite et sécurise l'infrastructure.
- **DevSecOps** : intègre la sécurité au développement.
- **RSSI** : dirige la stratégie de sécurité.$$,
$$Parcours et certifications$$,$$On y accède par un BUT/BTS, une licence, une école d'ingénieurs, ou en autodidacte avec des projets. Certifications connues : **CompTIA Security+**, **CCNA** (réseaux), **LPIC** (Linux), **OSCP** (pentest), **CISSP** (management). Vérifie prérequis et tarifs sur les sites officiels : ils évoluent.$$]);

select pg_temp.g('dns','DNS','reseaux',$$Domain Name System$$,$$Annuaire d'Internet : traduit un nom de domaine en adresse IP.$$,$$www.example.com → 192.0.2.10$$,array['dhcp','nat']);
select pg_temp.g('dhcp','DHCP','reseaux',$$Dynamic Host Configuration Protocol$$,$$Attribue automatiquement adresse IP, masque, passerelle et DNS aux appareils d'un réseau.$$,$$Un téléphone reçoit 192.168.1.25 en se connectant au Wi-Fi$$,array['dns','nat']);
select pg_temp.g('nat','NAT','reseaux',$$Network Address Translation$$,$$Traduit les adresses privées d'un réseau local en une adresse publique pour accéder à Internet.$$,$$192.168.1.10 sort sous l'adresse publique 203.0.113.5$$,array['dhcp','tcp']);
select pg_temp.g('tcp','TCP','reseaux',$$Transmission Control Protocol$$,$$Protocole de transport fiable, en mode connecté : il garantit la livraison et l'ordre des données.$$,$$Poignée de main SYN, SYN-ACK, ACK$$,array['nat','tls']);
select pg_temp.g('tls','TLS','web-internet',$$Transport Layer Security$$,$$Chiffre les échanges et authentifie le serveur par certificat ; c'est le « S » de HTTPS.$$,$$https://example.com$$,array['tcp']);
select pg_temp.g('xss','XSS','pentest',$$Cross-Site Scripting$$,$$Faille où un script injecté s'exécute dans le navigateur d'un autre utilisateur. On s'en protège en échappant les données affichées.$$,$$Un commentaire non échappé affiché tel quel dans une page$$,array['idor','cve']);
select pg_temp.g('idor','IDOR','pentest',$$Insecure Direct Object Reference$$,$$Faille de contrôle d'accès : en changeant un identifiant, on accède à la ressource d'un autre utilisateur.$$,$$/factures/1043 renvoyée sans vérifier que la facture appartient à l'utilisateur$$,array['xss','cve']);
select pg_temp.g('cve','CVE','cybersecurite',$$Common Vulnerabilities and Exposures$$,$$Identifiant public unique d'une vulnérabilité connue ; sa gravité est souvent notée par le score CVSS.$$,$$Format : CVE-ANNÉE-NUMÉRO$$,array['xss','idor']);
