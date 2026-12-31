#!/usr/bin/with-contenv bashio

frequency=$(bashio::config 'frequency')
protocols=$(bashio::config 'protocols')
log_output=$(bashio::config 'log_output')
disable_tpms=$(bashio::config 'disable_tpms')
retain=$(bashio::config 'retain')
extra_args=$(bashio::config 'extra_args')

mqtt_host=$(bashio::config 'mqtt_host')
mqtt_port=$(bashio::config 'mqtt_port')
mqtt_user=$(bashio::config 'mqtt_user')
mqtt_password=$(bashio::config 'mqtt_password')

if [ -z "${mqtt_host}" ] && bashio::services.available "mqtt"; then
    mqtt_host=$(bashio::services "mqtt" "host")
    mqtt_port=$(bashio::services "mqtt" "port")
    mqtt_user=$(bashio::services "mqtt" "username")
    mqtt_password=$(bashio::services "mqtt" "password")
fi

args=(-f "${frequency}" -M "time:iso:usec:tz")

if [ -n "${mqtt_host}" ]; then
    retain_int=0
    if [ "${retain}" = "true" ]; then
        retain_int=1
    fi
    mqtt_url="mqtt://${mqtt_host}:${mqtt_port}"
    if [ -n "${mqtt_user}" ]; then
        mqtt_url="${mqtt_url},user=${mqtt_user}"
    fi
    if [ -n "${mqtt_password}" ]; then
        mqtt_url="${mqtt_url},pass=${mqtt_password}"
    fi
    mqtt_url="${mqtt_url},retain=${retain_int},devices=rtl_433/rtl433-v4l/devices[/type][/model][/subtype][/channel][/id],events=rtl_433/rtl433-v4l/events,states=rtl_433/rtl433-v4l/states"
    args+=(-F "${mqtt_url}")
    bashio::log.info "Publishing MQTT to ${mqtt_host}:${mqtt_port} (topic prefix: rtl_433/rtl433-v4l/...)"
else
    bashio::log.warning "No MQTT broker configured or discovered; running without MQTT output."
fi

if [ "${log_output}" = "true" ]; then
    args+=(-F kv)
fi

if [ -n "${protocols}" ]; then
    IFS=', ' read -r -a proto_list <<< "${protocols}"
    for p in "${proto_list[@]}"; do
        if [ -n "${p}" ]; then
            args+=(-R "${p}")
        fi
    done
elif [ "${disable_tpms}" = "true" ]; then
    for p in 59 60 82 88 89 90 95 110 123 140 156 168 180 186 201 203; do
        args+=(-R "-${p}")
    done
fi

if [ -n "${extra_args}" ]; then
    read -r -a extra_arr <<< "${extra_args}"
    args+=("${extra_arr[@]}")
fi

bashio::log.info "Starting rtl_433 on ${frequency}..."
exec rtl_433 "${args[@]}"
