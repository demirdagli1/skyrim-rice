pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool ready: false
    property int temp: 0
    property int high: 0
    property int low: 0
    property int code: 0
    readonly property string condition: describe(code)
    readonly property string icon: iconFor(code)

    function describe(c) {
        if (c === 0) return "Clear";
        if (c <= 2) return "Partly cloudy";
        if (c === 3) return "Overcast";
        if (c <= 48) return "Foggy";
        if (c <= 67 || (c >= 80 && c <= 82)) return "Rainy";
        if (c <= 77 || c === 85 || c === 86) return "Snowy";
        return "Stormy";
    }
    function iconFor(c) {
        if (c === 0) return "weather-clear.svg";
        if (c <= 2) return "weather-partly.svg";
        if (c <= 48) return "weather-cloudy.svg";
        if (c <= 67 || (c >= 80 && c <= 82) || c >= 95) return "weather-rain.svg";
        return "weather-snow.svg";
    }

    function fetch() {
        const x = new XMLHttpRequest();
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || x.status !== 200) return;
            const d = JSON.parse(x.responseText);
            root.temp = Math.round(d.current.temperature_2m);
            root.code = d.current.weather_code;
            root.high = Math.round(d.daily.temperature_2m_max[0]);
            root.low = Math.round(d.daily.temperature_2m_min[0]);
            root.ready = true;
        };
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Theme.lat + "&longitude=" + Theme.lon +
               "&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1");
        x.send();
    }
    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.fetch() }
    // fetch again when the location file changes
    Connections { target: Theme; function onLatChanged() { root.fetch() } function onLonChanged() { root.fetch() } }
}
