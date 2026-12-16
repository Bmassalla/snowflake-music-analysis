-- =====================================================
-- init.sql : creation des tables et chargement des donnees
-- Environnement : Snowflake > Projects > Workspaces
-- Source : s3://course-snowflakes/sample/music/ (stage s3_data)
-- =====================================================
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE warehouse_DST;
USE DATABASE liora_db;
USE SCHEMA public;

-- Nettoyage (enfants d'abord) pour pouvoir relancer le script
DROP TABLE IF EXISTS PlaylistTrack;
DROP TABLE IF EXISTS Track;
DROP TABLE IF EXISTS Album;
DROP TABLE IF EXISTS Playlist;
DROP TABLE IF EXISTS Genre;
DROP TABLE IF EXISTS MediaType;
DROP TABLE IF EXISTS Artist;

-- Tables (parents avant enfants)
CREATE TABLE Artist (
    ArtistId  NUMBER PRIMARY KEY,
    Name      VARCHAR,
    BirthYear NUMBER,
    Country   VARCHAR
);

CREATE TABLE MediaType (
    MediaTypeId NUMBER PRIMARY KEY,
    Name        VARCHAR
);

CREATE TABLE Genre (
    GenreId NUMBER PRIMARY KEY,
    Name    VARCHAR
);

CREATE TABLE Playlist (
    PlaylistId NUMBER PRIMARY KEY,
    Name       VARCHAR
);

CREATE TABLE Album (
    AlbumId        NUMBER PRIMARY KEY,
    Title          VARCHAR,
    ArtistId       NUMBER REFERENCES Artist(ArtistId),
    ProductionYear NUMBER,
    CD_number      NUMBER
);

-- Colonnes dans l'ordre reel du fichier Track.csv
CREATE TABLE Track (
    TrackId      NUMBER PRIMARY KEY,
    Name         VARCHAR,
    AlbumId      NUMBER REFERENCES Album(AlbumId),
    MediaTypeId  NUMBER REFERENCES MediaType(MediaTypeId),
    GenreId      NUMBER REFERENCES Genre(GenreId),
    Composer     VARCHAR,
    Milliseconds NUMBER,
    Bytes        NUMBER,
    UnitPrice    NUMBER(10,2)
);

CREATE TABLE PlaylistTrack (
    PlaylistId NUMBER REFERENCES Playlist(PlaylistId),
    TrackId    NUMBER REFERENCES Track(TrackId),
    PRIMARY KEY (PlaylistId, TrackId)
);

-- File formats ('nan' et '\N' deviennent NULL)
CREATE OR REPLACE FILE FORMAT classic_csv
  TYPE = CSV
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('\\N', 'nan', 'NaN', 'null', 'NULL')
  ERROR_ON_COLUMN_COUNT_MISMATCH = TRUE;

CREATE OR REPLACE FILE FORMAT csv_error
  TYPE = CSV
  FIELD_DELIMITER = ','
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  NULL_IF = ('\\N', 'nan', 'NaN', 'null', 'NULL')
  ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE;

-- Chargement (tables parentes d'abord)
COPY INTO Artist        FROM @s3_data/music/Artist.csv        FILE_FORMAT = classic_csv;
COPY INTO MediaType     FROM @s3_data/music/MediaType.csv     FILE_FORMAT = classic_csv;
COPY INTO Genre         FROM @s3_data/music/Genre.csv         FILE_FORMAT = classic_csv;
COPY INTO Playlist      FROM @s3_data/music/Playlist.csv      FILE_FORMAT = classic_csv;
COPY INTO Album         FROM @s3_data/music/Album.csv         FILE_FORMAT = classic_csv;
COPY INTO Track         FROM @s3_data/music/Track.csv         FILE_FORMAT = csv_error ON_ERROR = 'CONTINUE';
COPY INTO PlaylistTrack FROM @s3_data/music/PlaylistTrack.csv FILE_FORMAT = classic_csv;

-- Verification des chargements
SELECT 'Artist' AS table_name, COUNT(*) AS nb_lignes FROM Artist
UNION ALL SELECT 'MediaType', COUNT(*) FROM MediaType
UNION ALL SELECT 'Genre', COUNT(*) FROM Genre
UNION ALL SELECT 'Playlist', COUNT(*) FROM Playlist
UNION ALL SELECT 'Album', COUNT(*) FROM Album
UNION ALL SELECT 'Track', COUNT(*) FROM Track
UNION ALL SELECT 'PlaylistTrack', COUNT(*) FROM PlaylistTrack;
