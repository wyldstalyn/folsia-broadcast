import json, unittest, copy
from pathlib import Path
from jsonschema import Draft202012Validator, FormatChecker, ValidationError
root=Path(__file__).resolve().parents[1]
schema=json.loads((root/'contract/snapshot.schema.json').read_text())
snapshot=json.loads((root/'contract/demo.snapshot.json').read_text())
validator=Draft202012Validator(schema,format_checker=FormatChecker())
def validate(data):
    validator.validate(data)
    ids=[p['id'] for p in data['projects']]
    if len(ids)!=len(set(ids)): raise ValueError('Duplicate project identity')
    for p in data['projects']:
        v=p['verification']
        if v['state']!='unknown' and (v['revision'] is None or v['checked_at'] is None):
            raise ValueError('Verification must identify its revision and observation time')
        if data['mode']=='demo' and p['update'] and p['update']['source']['kind']!='synthetic':
            raise ValueError('Demo fixture must not contain live provenance')
class ContractTests(unittest.TestCase):
    def test_example(self):
        Draft202012Validator.check_schema(schema); validate(snapshot)
    def test_fixture_matches_web(self):
        self.assertEqual((root/'web/demo-data.js').read_text(),'globalThis.FOLSIA_DEMO = '+json.dumps(snapshot)+';\n')
    def test_duplicates_rejected(self):
        d=copy.deepcopy(snapshot);d['projects'].append(d['projects'][0])
        with self.assertRaises(ValueError):validate(d)
    def test_bad_version(self):
        d=copy.deepcopy(snapshot);d['schema_version']='2.0.0'
        with self.assertRaises(ValidationError):validate(d)
    def test_invalid_time(self):
        d=copy.deepcopy(snapshot);d['generated_at']='yesterday'
        with self.assertRaises(ValidationError):validate(d)
    def test_unsafe_url(self):
        d=copy.deepcopy(snapshot);d['projects'][0]['dashboard_url']='javascript:alert(1)'
        with self.assertRaises(ValidationError):validate(d)
    def test_unproven_verification(self):
        d=copy.deepcopy(snapshot);d['projects'][0]['verification']['state']='live'
        with self.assertRaises(ValueError):validate(d)
    def test_private_provenance_rejected(self):
        d=copy.deepcopy(snapshot);d['projects'][0]['update']['source']['kind']='manual_import'
        with self.assertRaises(ValueError):validate(d)
    def test_empty_is_valid(self):
        d=copy.deepcopy(snapshot);d['projects']=[];validate(d)
if __name__=='__main__':unittest.main()
