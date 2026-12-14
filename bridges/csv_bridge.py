import csv 
from PySide6.QtCore import QModelIndex, Qt, Slot, Property, Signal, QUrl, QAbstractListModel
from PySide6.QtQml import QmlElement
from pathlib import Path

QML_IMPORT_NAME = "ArtHub"
QML_IMPORT_MAJOR_VERSION = 1

@QmlElement
class CsvBridge(QAbstractListModel):
    LinkRole = Qt.UserRole + 1
    pathChanged = Signal()
    unsavedChanged = Signal()

    def __init__(self, parent=None):
        super().__init__(parent)
        self._links = []
        self._path = ""
        self._unsaved = False

    def rowCount(self, parent=QModelIndex):
        return len(self._links)

    def data(self, index, role=Qt.DisplayRole):
        if index.isValid() and role == self.LinkRole:
            return self._links[index.row()]

    def roleNames(self):
        return {self.LinkRole: b"link"}

    def _set_unsaved(self, value, notify=unsavedChanged):
        if self._unsaved != value:
            self._unsaved = value
            self.unsavedChanged.emit()

    def save(self):
        try: 
            tmp = Path(self._path).with_suffix(".tmp")
            tmp.write_text("\n".join(self._links), encoding="utf-8")
            tmp.replace(self._path)
            return "saved"
        except Exception as e:
            return f"save failed: {e}"

    def appendLine(self, text):
        n = len(self._links)
        self.beginInsertRows(QModelIndex(), n, n)
        self._links.append(text)
        self.endInsertRows()
        


    @Slot(QUrl)
    def load(self, url):
        path = url.toLocalFile()
        text = Path(path).read_text(encoding="utf-8")
        links = []
        for line in text.splitlines():
            if line.strip():
                links.append(line.strip())
        self.beginResetModel()
        self._links = links
        self._path = path
        self.endResetModel()
        self._set_unsaved(False)

    @Slot(result=str)
    def returnRows(self):
        return len(self._links)

    @Slot(str, result=str)
    def addLink(self, text):
        text = text.strip()
        if not self._path:
            return "No file path set"
        else:
            self.appendLine(text)
            return self.save()