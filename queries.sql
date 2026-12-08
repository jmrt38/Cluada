-- Execute le fichier queries : 
-- docker compose exec -T db psql -U ada -d adakor < queries.sql | less

-- Sors le resultat de queries dans un fichier texte : 
-- docker compose exec -T db psql -U ada -d adakor < queries.sql > resultats.txt

-- 1. La liste des employé·e·s avec le nom de leur service, triée par service puis par nom.

SELECT e.nom, e.prenom, s.nom as "nom_service"
FROM employe e
JOIN service s ON e.service_id = s.id
ORDER BY "nom_service", e.nom ASC;


-- 2. Le nombre d'employé·e·s par service.

SELECT s.nom, COUNT(e.id) as "nb_employe"
FROM service s
LEFT JOIN employe e ON e.service_id = s.id
GROUP BY s.nom;



-- 3. Le chiffre d'affaires total de la machine à café sur la période, en euros.

SELECT SUM(prix_centimes / 100.0) as "Chiffre_affaire_en_€"
FROM transaction_cafe;



-- 4. Le nombre de cafés tirés par boisson — quelle est la boisson la plus populaire chez Adakor ?