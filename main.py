import sys
from pathlib import Path
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from bridges import importer_bridge
from bridges import csv_bridge
from bridges import storage_bridge

app = QGuiApplication(sys.argv)
engine = QQmlApplicationEngine()
engine.load(str(Path(__file__).parent / "qml" / "Main.qml"))
if not engine.rootObjects():
    sys.exit(-1)

code = app.exec()
del engine
sys.exit(code)
