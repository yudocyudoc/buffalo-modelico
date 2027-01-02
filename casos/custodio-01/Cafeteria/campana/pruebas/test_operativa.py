import tempfile, unittest,sys,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from preparar_operativa import prepare
class Operativa(unittest.TestCase):
    def test_particion_y_escenarios(self):
        e=Path(__file__).resolve().parents[3]/"evidencia"
        with tempfile.TemporaryDirectory()as d:
            p=Path(d);s=prepare(e,p)
            self.assertEqual(s["train"],["2025-01-05","2025-01-14"])
            self.assertEqual(s["validacion"],["2025-01-15","2025-01-28"])
            self.assertEqual(s["inicial_futuro"]["pendLeche1"],21.267)
            self.assertTrue(all(n>0 for n in s["n_train_por_tramo"]))
            self.assertEqual(len(json.loads((p/"casos.json").read_text())),17)
            self.assertIn("datos(673,16)",(p/"validacion.txt").read_text().splitlines()[1])
            self.assertIn("datos(1345,16)",(p/"futuro.txt").read_text().splitlines()[1])
if __name__=="__main__":unittest.main()
