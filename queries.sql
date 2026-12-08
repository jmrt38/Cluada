-- Execute le fichier queries : 
-- docker compose exec -T db psql -U ada -d adakor < queries.sql | less

-- Sors le resultat de queries dans un fichier texte : 
-- docker compose exec -T db psql -U ada -d adakor < queries.sql > resultats.txt && cat resultats.txt

-- 1. La liste des employé·e·s avec le nom de leur service, triée par service puis par nom.
-- observation : il y a 35 employés au total

SELECT e.nom, e.prenom, s.nom as "nom_service"
FROM employe e
JOIN service s ON e.service_id = s.id
ORDER BY "nom_service", e.nom ASC;


-- 2. Le nombre d'employé·e·s par service.
-- observation : Il y a beaucoup plus d'employé dans le servce conseil que dans les autres services

SELECT s.nom, COUNT(e.id) as "nb_employe"
FROM service s
LEFT JOIN employe e ON e.service_id = s.id
GROUP BY s.nom;



-- 3. Le chiffre d'affaires total de la machine à café sur la période, en euros.
-- observation : Le chiffre est de 904.6 €

SELECT SUM(prix_centimes / 100.0) as "Chiffre_affaire_en_€"
FROM transaction_cafe;



-- 4. Le nombre de cafés tirés par boisson — quelle est la boisson la plus populaire chez Adakor ?
-- observation : La boisson la plus populaire est l'expresso. Vu le grand nombre de boisson tirés,
-- l'ecart entre la plus populaire et la moins populaire n'est pas très grand.

SELECT boisson, COUNT(*) AS "nb_tirés"
FROM transaction_cafe
GROUP BY boisson
ORDER BY "nb_tirés" DESC;