-- =====================================================
-- star.sql : schema en etoile (analyse des tracks)
-- =====================================================
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE warehouse_DST;
USE DATABASE liora_db;

CREATE SCHEMA IF NOT EXISTS star_schema;
USE SCHEMA star_schema;

-- Dimensions
CREATE OR REPLACE TABLE DimArtist (
    ArtistId  NUMBER PRIMARY KEY,
    Name      VARCHAR,
    BirthYear NUMBER,
    Country   VARCHAR
);

CREATE OR REPLACE TABLE DimAlbum (
    AlbumId        NUMBER PRIMARY KEY,
    Title          VARCHAR,
    ProductionYear NUMBER,
    CD_number      NUMBER
);

CREATE OR REPLACE TABLE DimGenre (
    GenreId NUMBER PRIMARY KEY,
    Name    VARCHAR
);

CREATE OR REPLACE TABLE DimMediaType (
    MediaTypeId NUMBER PRIMARY KEY,
    Name        VARCHAR
);

CREATE OR REPLACE TABLE DimTrack (
    TrackId  NUMBER PRIMARY KEY,
    Name     VARCHAR,
    Composer VARCHAR
);

-- Table de faits (grain : un morceau d'un album)
CREATE OR REPLACE TABLE FactTrack (
    TrackId      NUMBER REFERENCES DimTrack(TrackId),
    AlbumId      NUMBER REFERENCES DimAlbum(AlbumId),
    ArtistId     NUMBER REFERENCES DimArtist(ArtistId),
    GenreId      NUMBER REFERENCES DimGenre(GenreId),
    MediaTypeId  NUMBER REFERENCES DimMediaType(MediaTypeId),
    Milliseconds NUMBER,
    Bytes        NUMBER,
    UnitPrice    NUMBER(10,2)
);

-- Peuplement depuis les tables normalisees
-- (les CREATE OR REPLACE ci-dessus vident les tables : le script est relancable)
INSERT INTO DimArtist    SELECT ArtistId, Name, BirthYear, Country FROM liora_db.public.Artist;
INSERT INTO DimAlbum     SELECT AlbumId, Title, ProductionYear, CD_number FROM liora_db.public.Album;
INSERT INTO DimGenre     SELECT GenreId, Name FROM liora_db.public.Genre;
INSERT INTO DimMediaType SELECT MediaTypeId, Name FROM liora_db.public.MediaType;
INSERT INTO DimTrack     SELECT TrackId, Name, Composer FROM liora_db.public.Track;

INSERT INTO FactTrack
SELECT t.TrackId, t.AlbumId, al.ArtistId, t.GenreId, t.MediaTypeId,
       t.Milliseconds, t.Bytes, t.UnitPrice
FROM liora_db.public.Track t
LEFT JOIN liora_db.public.Album al ON t.AlbumId = al.AlbumId;

-- Verification
SHOW TABLES IN SCHEMA liora_db.star_schema;
SELECT COUNT(*) AS nb_faits FROM FactTrack;
