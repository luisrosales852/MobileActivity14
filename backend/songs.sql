-- songs table (in postgres-db, database biblioteca)
-- run it on the VM: docker exec -i postgres-db psql -U admin -d biblioteca < songs.sql
-- the login uses the usuarios table from activity 10

create table if not exists songs (
    id bigint generated always as identity primary key,
    title text not null check (length(title) between 1 and 200),
    artist text not null check (length(artist) between 1 and 200),
    album text not null default '' check (length(album) <= 200),
    release_year integer not null check (release_year between 1900 and 2100)
);
