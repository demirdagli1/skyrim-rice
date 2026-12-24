pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real cpu: 0
    property real gpu: 0
    property real ramUsed: 0      // bytes
    property real ramTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    // temperatures in °C; -1 when the sensor is missing (or the dGPU is asleep)
    property int cpuTemp: -1
    property int gpuTemp: -1
    property int ramTemp: -1
    property int ssdTemp: -1
    property var cpuHist: []
    property var gpuHist: []
    property var ramHist: []
    property var diskHist: []
    readonly property int histLen: 40

    property var _lastCpu: null

    function push(arr, v) { const a = arr.slice(-(histLen - 1)); a.push(v); return a }
    function gib(b) { return (b / 1073741824).toFixed(1) + "G" }

    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }

    // GPU: only query nvidia-smi when the dGPU is already awake, so polling
    // never wakes it up and drains the battery.
    Process {
        id: gpuProc
        command: ["sh", "-c",
            "s=$(cat /sys/bus/pci/devices/0000:01:00.0/power/runtime_status 2>/dev/null); " +
            "if [ \"$s\" = active ]; then nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits; else echo 0, -1; fi"]
        stdout: StdioCollector { onStreamFinished: {
            const v = text.trim().split(",").map(x => parseFloat(x));
            root.gpu = v[0] || 0; root.gpuTemp = isNaN(v[1]) ? -1 : Math.round(v[1]);
            root.gpuHist = root.push(root.gpuHist, root.gpu);
        } }
    }
    // CPU package, hottest SSD and hottest RAM stick, found by sensor name
    // (hwmon numbers change between boots)
    Process {
        id: tempProc
        command: ["sh", "-c",
            "c=-1; n=-1; r=-1; for h in /sys/class/hwmon/hwmon*; do t=$(cat $h/temp1_input 2>/dev/null) || continue; t=$((t/1000)); " +
            "case $(cat $h/name) in coretemp|k10temp|zenpower) [ $t -gt $c ] && c=$t;; nvme) [ $t -gt $n ] && n=$t;; spd5118|jc42) [ $t -gt $r ] && r=$t;; esac; done; " +
            "echo $c $n $r"]
        stdout: StdioCollector { onStreamFinished: {
            const v = text.trim().split(" ").map(Number);
            root.cpuTemp = v[0]; root.ssdTemp = v[1]; root.ramTemp = v[2];
        } }
    }
    Process {
        id: diskProc
        command: ["df", "-B1", "--output=used,size", "/"]
        stdout: StdioCollector { onStreamFinished: {
            const l = text.trim().split("\n")[1].trim().split(/\s+/);
            root.diskUsed = +l[0]; root.diskTotal = +l[1];
            root.diskHist = root.push(root.diskHist, 100 * root.diskUsed / root.diskTotal);
        } }
    }

    Timer {
        interval: 2000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            const f = stat.text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = f[3] + f[4], total = f.reduce((a, b) => a + b, 0);
            if (root._lastCpu) {
                const dt = total - root._lastCpu.total, di = idle - root._lastCpu.idle;
                root.cpu = dt > 0 ? Math.round(100 * (1 - di / dt)) : 0;
                root.cpuHist = root.push(root.cpuHist, root.cpu);
            }
            root._lastCpu = { total: total, idle: idle };
            const m = {};
            for (const line of mem.text().split("\n")) {
                const p = line.split(/:\s+/);
                if (p.length === 2) m[p[0]] = parseInt(p[1]) * 1024;
            }
            if (!m.MemTotal) return;
            root.ramTotal = m.MemTotal; root.ramUsed = m.MemTotal - m.MemAvailable;
            root.ramHist = root.push(root.ramHist, 100 * root.ramUsed / root.ramTotal);
            gpuProc.running = true;
            tempProc.running = true;
            // FileView.reload() lands on the next tick, so read first, then refresh
            stat.reload(); mem.reload();
        }
    }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: diskProc.running = true }
}
