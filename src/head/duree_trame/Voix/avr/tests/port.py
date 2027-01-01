# SPDX-License-Identifier: GPL-2.0-only
"""Essai de l'emetteur reel sur un pseudo-terminal Linux, sans carte."""
import os
import select
import subprocess
import sys
import termios
import time
from pathlib import Path
import parler as p

nom = 'exemples/voyelles.txt'
maitre, esclave = os.openpty()
try:
    proc = subprocess.Popen([sys.executable,'../diphones_fr/parler.py','--delai','0.05',
                             '--port',os.ttyname(esclave),nom])
    try:
        for paquet in [p.PURGE,*p.convertir(p.indices(Path(nom)))]:
            recu = b''
            while len(recu)<len(paquet):
                assert select.select([maitre],[],[],2)[0], "delai de lecture"
                recu += os.read(maitre,128)
            assert recu==paquet
            assert termios.tcgetattr(esclave)[4:6]==[termios.B38400]*2
            time.sleep(0.001)
            os.write(maitre,{p.PURGE:b'R',p.FIN:b'.'}.get(paquet,b'+'))
        assert proc.wait(timeout=3)==0
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait()
finally:
    os.close(maitre)
    os.close(esclave)
print("Port serie Linux OK")
