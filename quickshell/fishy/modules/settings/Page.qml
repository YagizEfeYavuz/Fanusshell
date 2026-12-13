// Kaydırılabilir ayar sayfası iskeleti.
import QtQuick
import qs.theme

Flickable {
    id: page

    property string title
    default property alias content: column.data

    contentHeight: column.height + 24
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        width: page.width
        spacing: 12

        Text {
            text: page.title
            font.pixelSize: 26
            font.weight: Font.Medium
            color: Theme.on_surface
        }
    }
}
