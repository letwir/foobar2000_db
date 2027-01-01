CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS feature;

CREATE TABLE IF NOT EXISTS raw.listen_foobar2000_flac (
    track_key text NOT NULL,
    foobar_profile text NOT NULL DEFAULT 'default',
    source_path text NOT NULL,
    source_subsong integer,
    play_count integer,
    first_played_at timestamptz,
    last_played_at timestamptz,
    loved timestamptz,
    added_at timestamptz,
    rating smallint,
    source_db_name text,
    imported_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (track_key, foobar_profile),
    CHECK (play_count IS NULL OR play_count >= 0),
    CHECK (rating IS NULL OR rating BETWEEN 0 AND 5)
);

CREATE TABLE IF NOT EXISTS raw.listen_navidrome_flac (
    track_key text NOT NULL,
    user_id text NOT NULL,
    source_item_type text NOT NULL DEFAULT 'media_file',
    navidrome_media_file_id text,
    source_path text NOT NULL,
    disc_number integer,
    track_number integer,
    starred_at timestamptz,
    play_count integer,
    rating smallint,
    play_date timestamptz,
    rated_at timestamptz,
    source_db_name text,
    imported_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (track_key, user_id)
);

CREATE TABLE IF NOT EXISTS feature.listen_flac (
    track_key text PRIMARY KEY,
    source_path text NOT NULL,
    disc_number integer,
    track_number integer,
    user_ids text[] NOT NULL DEFAULT '{}',
    play_count integer,
    loved timestamptz,
    first_played_at timestamptz,
    last_played_at timestamptz,
    added_at timestamptz,
    rating smallint,
    rated_at timestamptz,
    matched_at timestamptz NOT NULL DEFAULT now()
);
