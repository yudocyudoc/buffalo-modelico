import json,glob,sys
import nbformat
from nbclient import NotebookClient
nb=nbformat.read(sys.argv[1],as_version=4);c=NotebookClient(nb,timeout=3600,kernel_name="python3")
try:c.execute()
finally:
    nbformat.write(nb,sys.argv[2])
    for x in nb.cells:
        if x.cell_type=="code":
            for o in x.outputs:
                print(o.get("text") or "\n".join(o.get("traceback",[])) or o.get("data",{}).get("text/plain",""))
            print("-----")
