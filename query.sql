-- =====================================================
-- query.sql : 11 requetes
-- =====================================================
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE warehouse_DST;
USE DATABASE liora_db;
USE SCHEMA public;

-- Q1
-- Donnez les titres des albums qui ont plus de 1 CD.
SELECT Title
FROM Album
WHERE CD_number > 1;

-- Q2
-- Donnez les morceaux produits en 2000 ou en 2002.
SELECT t.TrackId, t.Name, al.ProductionYear
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
WHERE al.ProductionYear IN (2000, 2002);

-- Q3
-- Donnez le nom et le compositeur des morceaux de Rock et de Jazz.
SELECT t.Name, t.Composer, g.Name AS Genre
FROM Track t
JOIN Genre g ON t.GenreId = g.GenreId
WHERE g.Name IN ('Rock', 'Jazz');

-- Q4
-- Donnez les 10 albums les plus longs.
SELECT al.AlbumId, al.Title, SUM(t.Milliseconds) AS Duree_ms
FROM Album al
JOIN Track t ON t.AlbumId = al.AlbumId
GROUP BY al.AlbumId, al.Title
ORDER BY Duree_ms DESC
LIMIT 10;

-- Q5
-- Donnez le nombre d'albums produits pour chaque artiste.
SELECT ar.ArtistId, ar.Name, COUNT(al.AlbumId) AS Nb_Albums
FROM Artist ar
LEFT JOIN Album al ON al.ArtistId = ar.ArtistId
GROUP BY ar.ArtistId, ar.Name
ORDER BY Nb_Albums DESC;

-- Q6
-- Donnez le nombre de morceaux produits par chaque artiste.
SELECT ar.ArtistId, ar.Name, COUNT(t.TrackId) AS Nb_Morceaux
FROM Artist ar
LEFT JOIN Album al ON al.ArtistId = ar.ArtistId
LEFT JOIN Track t ON t.AlbumId = al.AlbumId
GROUP BY ar.ArtistId, ar.Name
ORDER BY Nb_Morceaux DESC;

-- Q7
-- Donnez le genre de musique le plus ecoute dans les annees 2000.
-- Hypothese : aucune donnee d'ecoute n'existe ; "ecoute" = presence dans une
-- playlist, pour les albums produits entre 2000 et 2009.
SELECT g.Name AS Genre, COUNT(*) AS Nb_Ecoutes
FROM PlaylistTrack pt
JOIN Track t  ON pt.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Genre g  ON t.GenreId = g.GenreId
WHERE al.ProductionYear BETWEEN 2000 AND 2009
GROUP BY g.Name
ORDER BY Nb_Ecoutes DESC
LIMIT 1;

-- Q8
-- Donnez les noms de toutes les playlists ou figurent des morceaux de plus de 4 minutes.
SELECT DISTINCT p.Name
FROM Playlist p
JOIN PlaylistTrack pt ON pt.PlaylistId = p.PlaylistId
JOIN Track t ON t.TrackId = pt.TrackId
WHERE t.Milliseconds > 4 * 60 * 1000;

-- Q9
-- Donnez les morceaux de Rock dont les artistes sont en France.
SELECT t.TrackId, t.Name, ar.Name AS Artiste
FROM Track t
JOIN Genre g   ON t.GenreId = g.GenreId
JOIN Album al  ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
WHERE g.Name = 'Rock'
  AND ar.Country = 'France';

-- Q10
-- Donnez la moyenne des tailles des morceaux par genre musical.
SELECT g.Name AS Genre, AVG(t.Bytes) AS Taille_moyenne_octets
FROM Track t
JOIN Genre g ON t.GenreId = g.GenreId
GROUP BY g.Name
ORDER BY Taille_moyenne_octets DESC;

-- Q11
-- Donnez les playlist ou figurent des morceaux d'artistes nes avant 1990.
SELECT DISTINCT p.Name
FROM Playlist p
JOIN PlaylistTrack pt ON pt.PlaylistId = p.PlaylistId
JOIN Track t ON t.TrackId = pt.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
WHERE ar.BirthYear < 1990;
