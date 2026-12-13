import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dtechnology.memory"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // kB, from /proc/meminfo. Used = total - available, matching btop and free.
  property real totalKb: 0
  property real availableKb: 0
  readonly property real usedKb: Math.max(0, totalKb - availableKb)
  readonly property int percent: totalKb > 0 ? Math.round(usedKb / totalKb * 100) : 0

  function gib(kb) { return I18n.formatNumber(kb / 1048576, 1) }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  FileView {
    id: meminfo
    path: "/proc/meminfo"
    printErrors: false
    onLoaded: {
      var t = text()
      var total = /^MemTotal:\s+(\d+)/m.exec(t)
      var avail = /^MemAvailable:\s+(\d+)/m.exec(t)
      if (total && avail) {
        root.totalKb = Number(total[1])
        root.availableKb = Number(avail[1])
      }
    }
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    onTriggered: meminfo.reload()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.vertical ? "\u{F035B}\n" + root.percent : "\u{F035B} " + root.percent + "%"
    active: root.percent >= 90
    tooltipText: strings.t("tooltip").arg(root.gib(root.usedKb)).arg(root.gib(root.totalKb))
    onPressed: function(mouseButton) {
      if (root.bar) root.bar.run("omarchy-launch-or-focus-tui btop")
    }
  }
}
