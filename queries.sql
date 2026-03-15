/*
    Auteur : Tarik BAGNA
    Version : 1.0
    Objectif : Vue d'ensemble des ventes et clients
*/

-- 1. Nombre total de factures et chiffre d'affaires total
SELECT 
    COUNT(*) AS nombre_factures,
    SUM(Total) AS chiffre_affaires_total
FROM Invoice;

-- 2. Période couverte par les factures
SELECT 
    MIN(InvoiceDate) AS premiere_facture,
    MAX(InvoiceDate) AS derniere_facture
FROM Invoice;

-- 3. Chiffre d'affaires par année
SELECT 
    strftime('%Y', InvoiceDate) AS annee, 
    SUM(Total) AS chiffre_affaires
FROM Invoice
GROUP BY annee
ORDER BY annee;

-- 4. Chiffre d'affaires par mois
SELECT 
    strftime('%m', InvoiceDate) AS mois, 
    SUM(Total) AS chiffre_affaires
FROM Invoice
GROUP BY mois
ORDER BY mois;

-- 5. Écart entre le chiffre d'affaires mensuel min et max
WITH ventes_mensuelles AS (
    SELECT 
        strftime('%m', InvoiceDate) AS mois, 
        SUM(Total) AS chiffre_affaires
    FROM Invoice
    GROUP BY mois
)
SELECT 
    MAX(chiffre_affaires) - MIN(chiffre_affaires) AS ecart_min_max
FROM ventes_mensuelles;

-- 6. Chiffre d'affaires par pays avec pourcentage du total
WITH ventes_par_pays AS (
    SELECT 
        BillingCountry AS pays, 
        SUM(Total) AS chiffre_affaires
    FROM Invoice
    GROUP BY BillingCountry
)
SELECT 
    pays,
    chiffre_affaires,
    ROUND(chiffre_affaires * 100.0 / SUM(chiffre_affaires) OVER(), 2) AS pourcentage
FROM ventes_par_pays
ORDER BY chiffre_affaires DESC;

-- 7. Top 10 des clients par chiffre d'affaires
SELECT 
    C.FirstName AS prenom,
    C.LastName AS nom,
    SUM(I.Total) AS chiffre_affaires
FROM Invoice I
INNER JOIN Customer C ON I.CustomerId = C.CustomerId
GROUP BY C.CustomerId, C.FirstName, C.LastName
ORDER BY chiffre_affaires DESC
LIMIT 10;