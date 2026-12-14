import threading
import subprocess, sys
from PySide6.QtCore import QObject, QModelIndex, Qt, Slot, Property, Signal
from PySide6.QtQml import QmlElement
from pathlib import Path

#This is a stub file, to be expanded later

QML_IMPORT_NAME = "ArtHub"
QML_IMPORT_MAJOR_VERSION = 1

SCRIPT = Path(__file__).resolve().parent.parent / "Importer.py"


@QmlElement
class ImporterBridge(QObject):
    progress = Signal(int, int)
    finished  = Signal(bool, str)
    busyChangled = Signal()
    logLine = Signal(str)

    # We define 3 defs for the QML  reader. self._busy stores the threads busty state. _get_busy for QML busy calls. and _set_busy which emits Signals so that QML can re-evaluate bindings

    def __init__(self, parent=None):
        super().__init__(parent)
        self._busy = False

    def _get_busy(self):
        return self._busy

    busy = Property(bool, _get_busy, notify=busyChangled)

    def _set_busy(self, value):
        self._busy = value
        self.busyChangled.emit()


    def _run(self, func, *args, **kwargs):
        """Run func on a seperate background thread, report back via Signals"""
        if self._busy:
            #If Importer is already busy, do not accept additional commands
            return 

        self._set_busy(True)

        # define that the worker will run the script with the argument provided
        def worker():
            try:
                result = func(*args, **kwargs)
                self.finished.emit(True, str(result))
            except Exception as e:
                self.finished.emit(False, str(e))
            finally:
                self._set_busy(False)

        # ensure the worker works on a background thread
        threading.Thread(target=worker, daemon=True).start()

    # define run script function to run the importer script with arguments as a subprocess, and pipe the termial to a the subprocesses STDOUT
    def _run_script(self, cli_args):
        cmd = [sys.executable, "-u", str(SCRIPT), *cli_args]
        proc = subprocess.Popen(
            cmd,
            cwd = SCRIPT.parent,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            creationflags=subprocess.CREATE_NO_WINDOW,
        )
        self.logLine.emit(f"SCRIPT {cli_args}\n")
        for line in proc.stdout:
            self.logLine.emit(line.rstrip())
        code = proc.wait()
        if code != 0:
            raise RuntimeError(f"Importer exited with code {code}")
        return "Done"

    # Slot to take a qml list (cli_args) and _run (use a worker) _run_script with the cli_arg
    @Slot(list)
    def runScript(self, cli_args):
        self._run(self._run_script, cli_args)

