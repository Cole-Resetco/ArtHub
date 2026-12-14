import threading, os, shutil
from PySide6.QtCore import QModelIndex, Qt, Slot, Property, Signal, QUrl, QObject
from PySide6.QtQml import QmlElement
from pathlib import Path

QML_IMPORT_NAME = "ArtHub"
QML_IMPORT_MAJOR_VERSION = 1

@QmlElement
class ImageStore(QObject):
    failed = Signal(str)
    success = Signal(str)

    @Slot(str)
    def addImage(self, url):
        threading.Thread(target=self._worker, args=(str(url),), daemon=True).start()

    def _worker(self, rawurl):
            try:
                self.success.emit(self._store(rawurl))
            except Exception as e:
                self.failed.emit(f"Failed to Add Urls to storage")

    def _moveLocalFile(self, destination, Url):
        try: 
            path = Path(Url.toLocalFile())
            print(f"Path: {path}")
            ext = path.suffix
            name = path.name

            dest = f"{destination}/{name}.{ext}"
            print(f"Dest: {dest}")
        except: 
            print(f"Failed to obtain file info")
        try:
            shutil.copy(path, dest) 
            print(f"Copyied {name} to {dest}")
        except Exception as e:
            print(f"Unable to write to destination: {dest}. failed with: {e}")
        

    def _store(self, rawUrl):
        url = QUrl(rawUrl)
        dest = "./boards/temp/"
        if url.isLocalFile():
            print("Moving local file")
            self._moveLocalFile(dest, url)
        elif url.scheme() in ("http", "https"):
            raise ValueError("Web Url detected")


        
