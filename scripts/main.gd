extends Node2D

@onready var gold_label: Label = $UI/TopBar/GoldLabel
@onready var cash_label: Label = $UI/TopBar/CashLabel
@onready var diamond_label: Label = $UI/TopBar/DiamondLabel
@onready var plots_container: HBoxContainer = $UI/PlotsContainer
@onready var status_label: Label = $UI/StatusLabel

func _ready() -> void:
    WalletManager.balance_changed.connect(_on_balance_changed)
    FarmManager.crop_grown.connect(_on_crop_grown)
    FarmManager.crop_harvested.connect(_on_crop_harvested)
    _refresh_ui()
    _build_plots()

func _build_plots() -> void:
    for child in plots_container.get_children():
        child.queue_free()
    for i in range(FarmManager.plots.size()):
        var btn = Button.new()
        btn.text = "أرض %d\nفارغة" % (i + 1)
        btn.custom_minimum_size = Vector2(140, 140)
        btn.pressed.connect(_on_plot_pressed.bind(i))
        plots_container.add_child(btn)

func _on_plot_pressed(index: int) -> void:
    var plot = FarmManager.plots[index]
    if plot["ripe"]:
        var result = FarmManager.harvest(index)
        if not result.is_empty():
            var price = FarmManager.CROPS[result["crop_id"]]["sell_price"]
            WalletManager.earn("gold", price)
            status_label.text = "تم بيع %s، حصلت على %d ذهب" % [
                FarmManager.CROPS[result["crop_id"]]["name"], price
            ]
    elif plot["crop"] == "":
        # زراعة قمح افتراضية
        FarmManager.plant(index, "wheat")
        status_label.text = "تمت زراعة القمح في الأرض %d" % (index + 1)
    else:
        status_label.text = "المحصول ينمو..."

func _on_balance_changed(currency: String, _new_amount: int) -> void:
    _refresh_ui()

func _on_crop_grown(_plot_index: int) -> void:
    _refresh_ui()

func _on_crop_harvested(_plot_index: int, _crop_id: String, _amount: int) -> void:
    _refresh_ui()

func _refresh_ui() -> void:
    gold_label.text = "ذهب: %d" % WalletManager.get_balance("gold")
    cash_label.text = "نقد: %d" % WalletManager.get_balance("cash")
    diamond_label.text = "ألماس: %d" % WalletManager.get_balance("diamond")
    for i in range(FarmManager.plots.size()):
        if i >= plots_container.get_child_count():
            break
        var btn = plots_container.get_child(i)
        var plot = FarmManager.plots[i]
        if plot["ripe"]:
            btn.text = "أرض %d\nناضج!" % (i + 1)
        elif plot["crop"] != "":
            btn.text = "أرض %d\nينمو..." % (i + 1)
        else:
            btn.text = "أرض %d\nفارغة" % (i + 1)
