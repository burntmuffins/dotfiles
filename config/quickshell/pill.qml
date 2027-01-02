import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

/* good luck reading my code */
PanelWindow {
	id: pill

	// colors
	property color colBg: "#2d2424"
	property color colFg: "#fff7eb"
	property color colIcon: "#a38a8a"
	property color colDivider: "#9c8181"

	// font
	property string font: "DejaVu Sans"
	property int fontSize: 14

	// clock & date format
	property string clockFmtMin: "hh:mm a"
	property string clockFmtMax: "hh:mm a"
	property string dateFmtMin: "dd/MM/yyyy"

	property int batterypercent: undefined
	property string batIcon: ""
	property string isBatteryChargingOrNotCanYouTellMePlease: undefined
	property string batCharging: ""
	property string wifiSSID: undefined
	property bool clickedOn: false

	visible: true
	implicitWidth: 335
	implicitHeight: 42
	aboveWindows: false
	anchors.top: true
	margins {
		top: 5
		bottom: 3
	}

	color: "transparent"

	/* our scripts */
	Process {
		id: batProc
		running: true
		command: [ "sh", "-c", "$HOME/.config/quickshell/scripts/battery.sh" ]
		/* not sure if there's a better way to do this but atleast it works */
		stdout: SplitParser {
			onRead: data => {
				if (!data) return
				batterypercent = data

				if (batterypercent <= 85)
					batIcon = "";
				else if (batterypercent <= 50)
					batIcon = "";
				else if (batterypercent <= 25)
					batIcon = "";
				else if (batterypercent <= 5)
					batIcon = "";
				else
					batIcon = "";	
			}
		}
	}

	Process {
		id: batChargeProc
		running: true
		command: [ "sh", "-c", "$HOME/.config/quickshell/scripts/batteryStatus.sh" ]
		stdout: SplitParser {
			onRead: data => {
				if (!data) return

				isBatteryChargingOrNotCanYouTellMePlease = data
				if (isBatteryChargingOrNotCanYouTellMePlease == "on-line")
					batCharging = "  󱐋";
				else
					batCharging = "";
			}
		}
	}

	Process {
		id: wifiProc
		running: true
		command: [ "sh", "-c", "$HOME/.config/quickshell/scripts/wifi.sh" ]
		stdout: SplitParser {
			onRead: data => {
				if (!data) return
				wifiSSID = data
			}
		}
	}

	/* keep running our scripts and also change the battery icon
	   depending on our battery percentage */
	Timer {
		/* 1000ms (1 second)*/
		interval: 1000
		running: true
		repeat: true
		onTriggered: {
			batProc.running = true
			wifiProc.running = true
			batChargeProc.running = true
		}
	}

	/* rectangle is our lovely background with rounded corners */
	Rectangle {
		id: pillBg

		anchors.top: parent.top
		anchors.horizontalCenter: parent.horizontalCenter
		//anchors.centerIn: parent
		width: 320
		height: 42
		radius: height / 2
		color: pill.colBg

		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.LeftButton
			/* please fucking kill me the documentation is so fucking horrible */
			onClicked: {
				if (pill.clickedOn == false)
					pill.clickedOn = true;
				else
					pill.clickedOn = false;
			}
			//hoverEnabled: true
			//onContainsMouseChanged: pill.hovered = containsMouse
		}

		states: [
			State {
				name: "expand"
				when: clickedOn
				PropertyChanges {
					target: pillBg
					height: 85
					//width: 320
					radius: 35
				}
				PropertyChanges {
					target: pill
					implicitHeight: 90
					margins.bottom: -45
					aboveWindows: true
				}

				PropertyChanges {
					target: statsMin
					opacity: 0
				}
				PropertyChanges {
					target: statsMax
					opacity: 100
					visible: true
				}
			},

			/*State {
				name: "Hovered"
			}*/
		]

		transitions: [
			Transition {
				to: "expand"
				SequentialAnimation {
					PropertyAnimation {
						target: statsMin
						properties: "opacity"
						duration: 100
						easing.type: Easing.OutQuart
					}

					ParallelAnimation {
						PropertyAnimation {
							target: pillBg
							properties: "height, radius, width"
							duration: 300
							easing.type: Easing.OutBack
						}
						PropertyAnimation {
							target: statsMax
							properties: "opacity"
							duration: 0
							//easing.type: Easing.OutQuart
						}
					}
				}
			},

			Transition {
				from: "expand"
				SequentialAnimation {
					PropertyAnimation {
						target: pillBg
						properties: "height,width"
						duration: 200;
						easing.type: Easing.OutBack
					}
					PropertyAnimation {
						target: pill
						properties: "implicitHeight, margins.bottom"
						duration: 0
					}
				}
			},
		]

		// when minimized (pill) //
		RowLayout {
			id: statsMin
			anchors.centerIn: parent
			visible: true
			spacing: 5

			Text {
				id: clock

				color: pill.colFg
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: Qt.formatDateTime(new Date(), "hh:mm a")
				Timer {
					/* 1000ms (1 second) */
					interval: 1000
					running: true
					repeat: true
					onTriggered: clock.text = Qt.formatDateTime(new Date(), "hh:mm a")
				}
			}

			/* our divider */
			Rectangle { width: 1; height: 12; color: pill.colDivider; Layout.leftMargin: 3; Layout.rightMargin: 3; }

			Text {
				id: dateMin

				color: pill.colFg
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: Qt.formatDateTime(new Date(), "dd/MM/yyyy")
				Timer {
					/* 1000ms (1 second) */
					interval: 1000
					running: true
					repeat: true
					onTriggered: clock.text = Qt.formatDateTime(new Date(), "dd/MM/yyyy")
				}
			}

			Rectangle { width: 1; height: 12; color: pill.colDivider; Layout.leftMargin: 3; Layout.rightMargin: 3; }

			Text {
				id: batteryIcon

				color: pill.colIcon
				font { family: pill.font; pixelSize: pill.fontSize; bold: false }
				text: batIcon + batCharging
			}
		}

		/* pure bullshit!
		   when maximized (widened)*/
		ColumnLayout {
			id: statsMax
			anchors.centerIn: parent
			spacing: 0
			visible: false
			opacity: 0

			/*RowLayout {
				anchors.horizontalCenter: parent.horizontalCenter

				Text {
					id: dateMax
					font { family: pill.font; pixelSize: pill.fontSize; bold: false }
					color: pill.colIcon
					text: Qt.formatDateTime(new Date(), "d / M / yyyy")
					Timer {
						interval: 1000
						running: true
						repeat: true
						onTriggered: dateMax.text = Qt.formatDateTime(new Date(), "d / M / yyyy")
					}
				}
			}*/

			Text {
				id: clockMax
				anchors.horizontalCenter: parent.horizontalCenter
				color: pill.colFg
				font { family: pill.font; pixelSize: 20; bold: false }
				text: Qt.formatDateTime(new Date(), "hh:mm a")
				Timer {
					/* 1000ms (1 second) */
					interval: 1000
					running: true
					repeat: true
					onTriggered: clockMax.text = Qt.formatDateTime(new Date(), "hh:mm a")
				}
			}



			RowLayout {
				anchors.horizontalCenter: parent.horizontalCenter
				Text {
					id: batteryIconMax

					color: pill.colIcon
					font { family: pill.font; pixelSize: pill.fontSize; bold: false }
					text: batIcon + batCharging
				}

				Text {
					id: batteryMax

					color: pill.colIcon
					font { family: pill.font; pixelSize: pill.fontSize; bold: false }
					text: batterypercent + "%"
				}

				Rectangle { width: 1; height: 12; color: pill.colDivider; Layout.leftMargin: 3; Layout.rightMargin: 3; }

				Text {
					id: wifiIconMax

					color: pill.colIcon
					font { family: pill.font; pixelSize: pill.fontSize; bold: false }
					text: "󰤢"
				}

				Text {
					id: wifiMax

					color: pill.colIcon
					font { family: pill.font; pixelSize: pill.fontSize; bold: false }
					text: wifiSSID
				}
			}
		}
	}
}
