import sys
import unittest
import tempfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from preparar import preparar, tramo

class Preparacion(unittest.TestCase):
    def test_tramos(self):
        self.assertEqual([tramo(x) for x in [0,6,7,10,11,15,16,30]],[0,0,1,1,2,2,3,3])
    def test_snapshot(self):
        evidencia=Path(__file__).resolve().parents[3]/"evidencia"
        with tempfile.TemporaryDirectory() as d:
            r=preparar(evidencia,Path(d))
            a=r["2024"]; b=r["enero_politica"]
            self.assertEqual([a["totales"][q] for q in ["compra","venta","merma","residual"]],[5655,4083,1348,224])
            self.assertEqual([b["totales"][q] for q in ["compra","venta","merma","residual"]],[385,277,70,38])
            self.assertEqual(a["dias_sin_merma_registrada"],151)
            self.assertEqual(a["dias_compra_igual_venta"],110)
            self.assertEqual(a["dias_conteo_pan"],0)
            self.assertEqual(a["totales"]["folios_bebida_pan"],3197)
            self.assertEqual(a["totales"]["pares_americano_pan"],1242)
            self.assertEqual([q["grupos"] for q in r["muestra"]],[619,433,313,96])
            self.assertEqual([q["sin_pago"] for q in r["muestra"]],[51,36,41,23])
if __name__=="__main__":
    unittest.main()
