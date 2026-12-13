// Tonal yüzeyli grup kutusu.
import QtQuick
import qs.theme

Rectangle {
    default property alias content: column.data

    width: parent?.width ?? 0
    height: column.height + 20
    radius: 24
    color: Theme.surface_container

    Column {
        id: column
        x: 10
        y: 10
        width: parent.width - 20
        spacing: 4
    }
}
