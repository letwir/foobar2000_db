import unittest

from ingest import build_foobar_listen_rows, track_key


class ListenFlacTests(unittest.TestCase):
    def test_virtual_track_key_uses_source_and_track_number(self):
        self.assertEqual(
            track_key(r"file://M:\Music\album.flac.#-#.001.Title.flac", 1),
            r"file://M:\Music\album.flac#01-01",
        )

    def test_rows_reuse_foobar_statistics(self):
        rows = build_foobar_listen_rows(
            {
                'track': {
                    'filepath': 'file://M:/Music/song.flac',
                    'tracknumber': '2/10',
                    'source_subsong': 0,
                    'play_count': 4,
                    'first_played_at': 'first',
                    'last_played_at': 'last',
                    'added_at': 'added',
                    'rating': 5,
                }
            },
            'host-a',
            'metadb.sqlite',
        )
        self.assertEqual(rows[0][0], 'file://M:/Music/song.flac#01-02')
        self.assertEqual(rows[0][1], 'host-a')
        self.assertEqual(rows[0][4], 4)
        self.assertEqual(rows[0][9], 5)


if __name__ == '__main__':
    unittest.main()
