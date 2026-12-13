# İlk istek başarısız olursa (açılışta internet yok) kısa süre sonra yeniden denenir.
. "$(dirname -- "$0")/lib.sh"
fake curl 'n=$(grep -c "^curl " "$LOG"); ((n == 1)) && exit 6
echo "{\"current_condition\":[{\"temp_C\":\"7\",\"weatherCode\":\"113\",\"weatherDesc\":[{\"value\":\"Sunny\"}]}],\"weather\":[{\"maxtempC\":\"9\",\"mintempC\":\"1\"}]}"'
echo '{"items":{"weather":{"on":true}},"city":"Ankara","note":""}' >"$XDG_CONFIG_HOME/fanusshell/widgets.json"
run_qml weather
finish
