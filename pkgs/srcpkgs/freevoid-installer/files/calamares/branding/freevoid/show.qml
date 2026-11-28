import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    function nextSlide() { presentation.goToNextSlide(); }
    Timer { interval: 6000; running: presentation.activatedInCalamares; repeat: true; onTriggered: nextSlide() }

    Slide {
        Rectangle { anchors.fill: parent; color: "#14161c" }
        Image { source: "logo.png"; width: 260; fillMode: Image.PreserveAspectFit; anchors.centerIn: parent; anchors.verticalCenterOffset: -60 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.72; color: "#e6e6e6"; font.pixelSize: 22
               text: "Installing FreeVoid — minimal, fast, built for gaming" }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#14161c" }
        Text { anchors.centerIn: parent; color: "#e6e6e6"; font.pixelSize: 20; horizontalAlignment: Text.AlignHCenter
               text: "Steam, Heroic, Sober and GameMode are ready to go.\nThe zen kernel keeps games smooth and responsive." }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#14161c" }
        Text { anchors.centerIn: parent; color: "#e6e6e6"; font.pixelSize: 20; horizontalAlignment: Text.AlignHCenter
               text: "NVIDIA GPU? The right driver is detected and installed for you." }
    }
}
