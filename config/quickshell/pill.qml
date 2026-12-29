import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

PanelWindow {
	id: pill

	// colors
	property color colBg: "#2d2424"
	property color colFg: "#fff7eb"
	property color colIcon: "#a38a8a"

	// font
	property string font: "DejaVu Sans"
	property int fontSize: 13

	property var batterypercent: "100%"

	visible: true
	implicitWidth: 160
	implicitHeight: 30
	anchors.top: true
	margins {
		top: 6
		bottom: 3
	}

	color: "transparent"

	Process {
		id: batProc
		running: true
		command: [ "sh", "-c", "/home/krunchy/.config/quickshell/battery.sh" ]
		/* not sure if there's a better way to do this but atleast it works */
		stdout: SplitParser {
			onRead: data => {
				if (!data) return
				batterypercent = data
			}
		}
	}

	/* keep running our battery script */
	Timer {
		/* 1000ms (1 second)*/
		interval: 1000
		running: true
		repeat: true
		onTriggered: {
			batProc.running = true
		}
	}

	/* our lovely background with rounded corners */
	Rectangle {
		anchors.fill: parent
		radius: height / 2
		color: pill.colBg

		/* organize them nicely */
		RowLayout {
			anchors.centerIn: parent
			spacing: 8

			Text {
				id: clock

				color: pill.colFg
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: Qt.formatDateTime(new Date(), "hh:mm A")
				Timer {
					/* 1000ms (1 second) */
					interval: 1000
					running: true
					repeat: true
					onTriggered: clock.text = Qt.formatDateTime(new Date(), "hh:mm A")
				}
			}

			Text {
				id: battery

				color: pill.colFg
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: batterypercent
			}

			Text {
				id: batteryicon

				color: pill.colIcon
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: "󰁿"
			}
		}
	}
}
