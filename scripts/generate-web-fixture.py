from pathlib import Path
import json
root = Path(__file__).resolve().parents[1]
data = json.loads((root / 'contract/demo.snapshot.json').read_text())
(root / 'web/demo-data.js').write_text('globalThis.FOLSIA_DEMO = ' + json.dumps(data) + ';\n')
