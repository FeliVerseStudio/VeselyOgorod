extends Control

const SAVE_PATH := "user://garden.save"
var coins := 20
var seeds := 5
var plots := [0, 0, 0, 0, 0, 0]
var grown_at := [0, 0, 0, 0, 0, 0]
var last_gift_day := -1
var plot_buttons: Array[Button] = []
var stats: Label
var message: Label
var tick := 0.0

func _ready() -> void:
    _load_game()
    var bg := ColorRect.new()
    bg.color = Color("#c9edb1")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var ui := VBoxContainer.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_theme_constant_override("separation", 20)
    ui.offset_left = 24
    ui.offset_top = 55
    ui.offset_right = -24
    ui.offset_bottom = -40
    add_child(ui)
    var title := Label.new()
    title.text = "ВЕСЁЛЫЙ ОГОРОД"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    ui.add_child(title)
    stats = Label.new()
    stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats.add_theme_font_size_override("font_size", 28)
    ui.add_child(stats)
    message = Label.new()
    message.text = "Нажми на грядку, чтобы посадить семечко!"
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.add_theme_font_size_override("font_size", 22)
    ui.add_child(message)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    ui.add_child(grid)
    for i in range(6):
        var button := Button.new()
        button.custom_minimum_size = Vector2(300, 130)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.size_flags_vertical = Control.SIZE_EXPAND_FILL
        button.add_theme_font_size_override("font_size", 25)
        button.pressed.connect(_on_plot.bind(i))
        grid.add_child(button)
        plot_buttons.append(button)
    var buy := Button.new()
    buy.text = "Купить 3 семечка — 5 монет"
    buy.custom_minimum_size.y = 85
    buy.add_theme_font_size_override("font_size", 22)
    buy.pressed.connect(_buy_seeds)
    ui.add_child(buy)
    var gift := Button.new()
    gift.text = "Ежедневный подарок: +3 монеты"
    gift.custom_minimum_size.y = 85
    gift.add_theme_font_size_override("font_size", 22)
    gift.pressed.connect(_gift)
    ui.add_child(gift)
    _refresh()

func _process(delta: float) -> void:
    tick += delta
    if tick >= 0.5:
        tick = 0.0
        _refresh()

func _on_plot(i: int) -> void:
    var now := int(Time.get_unix_time_from_system())
    if plots[i] == 0:
        if seeds <= 0:
            message.text = "Семечки закончились!"
            return
        seeds -= 1
        plots[i] = 1
        grown_at[i] = now + 15
        message.text = "Посадили! Урожай через 15 секунд."
    elif now >= grown_at[i]:
        plots[i] = 0
        grown_at[i] = 0
        coins += 4
        message.text = "Урожай собран! +4 монеты"
    else:
        message.text = "Растение ещё растёт."
    _save_game()
    _refresh()

func _buy_seeds() -> void:
    if coins >= 5:
        coins -= 5
        seeds += 3
        message.text = "Куплено 3 семечка!"
        _save_game()
    else:
        message.text = "Не хватает монет."
    _refresh()

func _gift() -> void:
    var day := int(Time.get_unix_time_from_system() / 86400.0)
    if last_gift_day == day:
        message.text = "Сегодня подарок уже получен."
        return
    last_gift_day = day
    coins += 3
    message.text = "Подарок получен!"
    _save_game()
    _refresh()

func _refresh() -> void:
    stats.text = "%d монет     %d семян" % [coins, seeds]
    var now := int(Time.get_unix_time_from_system())
    for i in range(6):
        if plots[i] == 0:
            plot_buttons[i].text = "Грядка %d\nПосадить" % (i + 1)
        elif now >= grown_at[i]:
            plot_buttons[i].text = "ГОТОВО!\nСобрать +4 монеты"
        else:
            plot_buttons[i].text = "Растёт...\n%d сек." % maxi(0, grown_at[i] - now)

func _save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_var({"coins": coins, "seeds": seeds, "plots": plots, "grown_at": grown_at, "last_gift_day": last_gift_day})

func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not file:
        return
    var data = file.get_var()
    if data is Dictionary:
        coins = int(data.get("coins", coins))
        seeds = int(data.get("seeds", seeds))
        plots = data.get("plots", plots)
        grown_at = data.get("grown_at", grown_at)
        last_gift_day = int(data.get("last_gift_day", -1))
