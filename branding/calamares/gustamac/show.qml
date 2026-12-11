import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation
    function nextSlide() { presentation.goToNextSlide(); }
    Timer { id: t; interval: 9000; running: presentation.activatedInCalamares; repeat: true; onTriggered: nextSlide() }

    Repeater {
        model: [
            ["Bem-vindo ao Gustamac", "Bonito, rápido e estável. Visual de vidro, feito para o dia a dia."],
            ["Seus jogos", "Steam e Roblox já vêm instalados. Os efeitos se ajustam sozinhos durante o jogo."],
            ["Programas do Windows e Android", "Dê dois cliques num .exe ou .apk e pronto: abre como qualquer app."],
            ["Seguro contra imprevistos", "Antes de cada atualização é criado um ponto de restauração automático."],
            ["Loja de apps", "Abra a Central de Apps e instale milhares de apps com um clique."]
        ]
        Slide {
            Rectangle { anchors.fill: parent; gradient: Gradient {
                GradientStop { position: 0.0; color: "#1E2A78" } GradientStop { position: 1.0; color: "#6A2C7A" } } }
            Rectangle { anchors.centerIn: parent; width: parent.width * 0.8; height: parent.height * 0.55; radius: 24
                color: "#22FFFFFF"; border.color: "#66FFFFFF"; border.width: 1 }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -30; text: modelData[0]
                color: "white"; font.pixelSize: 30; font.weight: Font.DemiBold; font.family: "Inter" }
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 25; width: parent.width * 0.7
                horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: modelData[1]
                color: "#E8E6FF"; font.pixelSize: 17; font.family: "Inter" }
        }
    }
    function onActivate() { t.running = true }
    function onLeave() { t.running = false }
}
