extends Node

signal crop_grown(plot_index: int)
signal crop_harvested(plot_index: int, crop_id: String, amount: int)

# 4 قطع أرض، كل قطعة يمكنها زراعة محصول واحد
var plots: Array = [
    {"crop": "", "stage": 0, "timer": 0.0, "ripe": false},
    {"crop": "", "stage": 0, "timer": 0.0, "ripe": false},
    {"crop": "", "stage": 0, "timer": 0.0, "ripe": false},
    {"crop": "", "stage": 0, "timer": 0.0, "ripe": false}
]

# تعريف المحاصيل: وقت النمو (ثواني)، سعر البيع
const CROPS = {
    "wheat": {"grow_time": 5.0, "sell_price": 10, "name": "قمح"},
    "carrot": {"grow_time": 8.0, "sell_price": 18, "name": "جزر"},
    "tomato": {"grow_time": 12.0, "sell_price": 30, "name": "طماطم"}
}

func plant(plot_index: int, crop_id: String) -> bool:
    if plot_index < 0 or plot_index >= plots.size():
        return false
    if plots[plot_index]["crop"] != "":
        return false
    if not CROPS.has(crop_id):
        return false
    plots[plot_index]["crop"] = crop_id
    plots[plot_index]["stage"] = 0
    plots[plot_index]["timer"] = 0.0
    plots[plot_index]["ripe"] = false
    return true

func _process(delta: float) -> void:
    for i in range(plots.size()):
        var plot = plots[i]
        if plot["crop"] == "" or plot["ripe"]:
            continue
        plot["timer"] += delta
        var grow_time = CROPS[plot["crop"]]["grow_time"]
        if plot["timer"] >= grow_time:
            plot["ripe"] = true
            crop_grown.emit(i)

func harvest(plot_index: int) -> Dictionary:
    if plot_index < 0 or plot_index >= plots.size():
        return {}
    var plot = plots[plot_index]
    if not plot["ripe"]:
        return {}
    var crop_id = plot["crop"]
    var amount = 1
    plot["crop"] = ""
    plot["stage"] = 0
    plot["timer"] = 0.0
    plot["ripe"] = false
    crop_harvested.emit(plot_index, crop_id, amount)
    return {"crop_id": crop_id, "amount": amount}
