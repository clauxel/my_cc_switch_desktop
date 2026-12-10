import json, os, pathlib, sqlite3
root = pathlib.Path(os.environ.get('USERPROFILE') or os.path.expanduser('~'))
path = root / '.cc-switch' / 'cc-switch.db'
assert path.is_file(), f'Application database not created: {path.name}'
with sqlite3.connect(path.as_uri() + '?mode=ro', uri=True) as db:
    assert db.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
    tables = [r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type='table'")]
    assert 'providers' in tables, 'Provider schema missing'
pathlib.Path('evidence/database.json').write_text(json.dumps({'integrity': 'ok', 'tables': len(tables), 'providers_table': True}))
