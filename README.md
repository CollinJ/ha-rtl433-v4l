# rtl_433 (RTL-SDR Blog V4L) Home Assistant Add-on

A standalone Home Assistant add-on repository that builds [`rtl_433`](https://github.com/merbanan/rtl_433) (`25.12`) linked against the official [`rtlsdrblog/rtl-sdr-blog`](https://github.com/rtlsdrblog/rtl-sdr-blog) driver (`V1.4.1`) for **RTL-SDR Blog V4L (`R828S`)** and **V4 (`R828D`)** tuner support.

Because `config.yaml` intentionally omits an `image:` key, Home Assistant OS compiles the add-on locally directly on your server (~1–2 minutes).

## Installation

1. In Home Assistant, go to **Settings → Add-ons → Add-on Store**.
2. Click **`⋮`** (top-right) → **Repositories**.
3. Add `https://github.com/CollinJ/ha-rtl433-v4l` and click **Add**.
4. Refresh the Add-on Store and install **`rtl_433 (RTL-SDR Blog V4L)`**.
5. Enable **Start on boot** and **Watchdog**, then click **Start**.

## MQTT & Auto Discovery

- Automatically discovers and connects to Home Assistant's **Mosquitto broker** add-on (or you can specify external broker settings in the add-on configuration).
- Publishes using the standard `rtl_433/rtl433-v4l/...` topic hierarchy, compatible with **`rtl_433 MQTT Auto Discovery`**.
- Console key-value output (`-F kv`) is enabled by default so decoded packets appear immediately in the add-on **Logs** tab.
