extends Control

const SAVE_PATH := "user://garden.save"
var coins := 20
var seeds := 5
var plots := [0, 0, 0, 0, 0, 0]
var grown_at := [0, 0, 0, 0, 0, 0]
var last_gift_day := -1
var harvest_count := 0
var profit_level := 1
var upgrade_button: Button
var sprinkler_button: Button
var tractor_button: Button
var planter_button: Button
var planter_level := 0
var planter_index := 0
var planter_elapsed := 0.0
var sprinkler_level := 0
var tractor_level := 0
var water_index := 0
var harvest_index := 0
var water_elapsed := 0.0
var tractor_elapsed := 0.0
var plot_buttons: Array[Button] = []
var crop_icons: Array[Label] = []
var crop_captions: Array[Label] = []
var stats: Label
var message: Label
var tick := 0.0
var route_label: Label
var soil_button: Button
var rain_button: Button
var soil_level := 0
var rain_until := 0
var rain_cooldown_until := 0
var rain_elapsed := 0.0

func _ready() -> void:
    _load_game()
    var bg := ColorRect.new()
    bg.color = Color("#5aaf74")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.offset_left = 24
    scroll.offset_top = 30
    scroll.offset_right = -24
    scroll.offset_bottom = -30
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    var ui := VBoxContainer.new()
    ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    ui.add_theme_constant_override("separation", 10)
    scroll.add_child(ui)
    var title := Label.new()
    title.text = "🌻 МОЯ ВЕСЁЛАЯ ФЕРМА 🌻"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 34)
    title.add_theme_color_override("font_color", Color("#fff9d8"))
    title.add_theme_color_override("font_shadow_color", Color("#386c32"))
    title.add_theme_constant_override("shadow_offset_x", 2)
    title.add_theme_constant_override("shadow_offset_y", 3)
    ui.add_child(title)
    stats = Label.new()
    stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stats.add_theme_font_size_override("font_size", 28)
    stats.add_theme_color_override("font_color", Color("#fff9d8"))
    ui.add_child(stats)
    message = Label.new()
    message.text = "Нажми на грядку, чтобы посадить семечко!"
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.add_theme_font_size_override("font_size", 19)
    message.add_theme_color_override("font_color", Color("#234d28"))
    ui.add_child(message)
    route_label = Label.new()
    route_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    route_label.add_theme_font_size_override("font_size", 18)
    route_label.add_theme_color_override("font_color", Color("#24542b"))
    ui.add_child(route_label)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    ui.add_child(grid)
    for i in range(6):
        var button := Button.new()
        button.custom_minimum_size = Vector2(300, 155)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.size_flags_vertical = Control.SIZE_EXPAND_FILL
        button.add_theme_font_size_override("font_size", 25)
        _style_button(button, Color("#a46b3e"), Color("#754522"))
        button.pressed.connect(_on_plot.bind(i))
        grid.add_child(button)
        plot_buttons.append(button)
        var crop_layout := VBoxContainer.new()
        crop_layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        crop_layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
        crop_layout.alignment = BoxContainer.ALIGNMENT_CENTER
        button.add_child(crop_layout)
        var icon_label := Label.new()
        icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        icon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        icon_label.add_theme_font_size_override("font_size", 57)
        crop_layout.add_child(icon_label)
        crop_icons.append(icon_label)
        var caption_label := Label.new()
        caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        caption_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        caption_label.add_theme_font_size_override("font_size", 20)
        caption_label.add_theme_color_override("font_color", Color("#fffbe7"))
        crop_layout.add_child(caption_label)
        crop_captions.append(caption_label)
    var buy := Button.new()
    buy.text = "Купить 3 семечка — 5 монет"
    buy.custom_minimum_size.y = 64
    buy.add_theme_font_size_override("font_size", 22)
    _style_button(buy, Color("#f4ba42"), Color("#ae6d1c"))
    buy.pressed.connect(_buy_seeds)
    ui.add_child(buy)
    var gift := Button.new()
    gift.text = "Ежедневный подарок: +3 монеты"
    gift.custom_minimum_size.y = 64
    gift.add_theme_font_size_override("font_size", 22)
    _style_button(gift, Color("#56b85a"), Color("#287c37"))
    gift.pressed.connect(_gift)
    ui.add_child(gift)
    upgrade_button = Button.new()
    upgrade_button.custom_minimum_size.y = 64
    upgrade_button.add_theme_font_size_override("font_size", 22)
    _style_button(upgrade_button, Color("#5489d4"), Color("#28528c"))
    upgrade_button.pressed.connect(_upgrade_profit)
    ui.add_child(upgrade_button)
    sprinkler_button = Button.new()
    sprinkler_button.custom_minimum_size.y = 64
    sprinkler_button.add_theme_font_size_override("font_size", 20)
    _style_button(sprinkler_button, Color("#4daecf"), Color("#27738b"))
    sprinkler_button.pressed.connect(_upgrade_sprinkler)
    ui.add_child(sprinkler_button)
    tractor_button = Button.new()
    tractor_button.custom_minimum_size.y = 64
    tractor_button.add_theme_font_size_override("font_size", 20)
    _style_button(tractor_button, Color("#df9144"), Color("#95531c"))
    tractor_button.pressed.connect(_upgrade_tractor)
    ui.add_child(tractor_button)
    planter_button = Button.new()
    planter_button.custom_minimum_size.y = 64
    planter_button.add_theme_font_size_override("font_size", 20)
    _style_button(planter_button, Color("#8d75ce"), Color("#594194"))
    planter_button.pressed.connect(_upgrade_planter)
    ui.add_child(planter_button)
    soil_button = Button.new()
    soil_button.custom_minimum_size.y = 64
    soil_button.add_theme_font_size_override("font_size", 20)
    _style_button(soil_button, Color("#8eaf51"), Color("#557329"))
    soil_button.pressed.connect(_upgrade_soil)
    ui.add_child(soil_button)
    rain_button = Button.new()
    rain_button.custom_minimum_size.y = 64
    rain_button.add_theme_font_size_override("font_size", 20)
    _style_button(rain_button, Color("#558fc5"), Color("#28578a"))
    rain_button.pressed.connect(_activate_rain)
    ui.add_child(rain_button)
    _refresh()

func _style_button(button: Button, fill: Color, edge: Color) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = fill
    normal.border_color = edge
    normal.set_border_width_all(5)
    normal.set_corner_radius_all(22)
    normal.shadow_color = Color(0.12, 0.20, 0.10, 0.35)
    normal.shadow_size = 7
    normal.content_margin_left = 8
    normal.content_margin_right = 8
    button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = fill.lightened(0.12)
    button.add_theme_stylebox_override("hover", hover)
    var pressed := normal.duplicate()
    pressed.bg_color = fill.darkened(0.15)
    pressed.shadow_size = 2
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_color_override("font_color", Color("#fff9e9"))
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    button.add_theme_color_override("font_pressed_color", Color.WHITE)

func _process(delta: float) -> void:
    water_elapsed += delta
    rain_elapsed += delta
    tractor_elapsed += delta
    planter_elapsed += delta
    if rain_until > int(Time.get_unix_time_from_system()) and rain_elapsed >= 1.0:
        rain_elapsed = 0.0
        for i in range(plots.size()):
            if plots[i] == 1:
                grown_at[i] = maxi(int(Time.get_unix_time_from_system()), int(grown_at[i]) - 1)
        _save_game()
    if sprinkler_level > 0 and water_elapsed >= maxf(0.7, 6.0 / float(sprinkler_level)):
        water_elapsed = 0.0
        _water_next_plot()
    if tractor_level > 0 and tractor_elapsed >= maxf(0.7, 6.0 / float(tractor_level)):
        tractor_elapsed = 0.0
        _harvest_next_plot()
    if planter_level > 0 and planter_elapsed >= maxf(0.7, 6.0 / float(planter_level)):
        planter_elapsed = 0.0
        _plant_next_plot()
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
        _collect_plot(i)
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

func _upgrade_profit() -> void:
    var cost := profit_level * 25
    if coins < cost:
        message.text = "Для улучшения нужно %d монет." % cost
        return
    coins -= cost
    profit_level += 1
    message.text = "Улучшено! Урожай теперь приносит %d монет." % ((3 + profit_level + soil_level) * (1 + sprinkler_level))
    _save_game()
    _refresh()

func _collect_plot(i: int) -> void:
    plots[i] = 0
    grown_at[i] = 0
    var reward := (3 + profit_level + soil_level) * (1 + sprinkler_level)
    coins += reward
    harvest_count += 1
    message.text = "Урожай собран! +%d монет" % reward
    _save_game()

func _water_next_plot() -> void:
    var i := water_index % plots.size()
    water_index += 1
    if plots[i] == 1:
        grown_at[i] = maxi(int(Time.get_unix_time_from_system()), int(grown_at[i]) - 2)
        _save_game()

func _harvest_next_plot() -> void:
    var i := harvest_index % plots.size()
    harvest_index += 1
    if plots[i] == 1 and int(Time.get_unix_time_from_system()) >= int(grown_at[i]):
        _collect_plot(i)

func _upgrade_sprinkler() -> void:
    var cost := 20 * (sprinkler_level + 1)
    if coins < cost:
        message.text = "Для поливалки нужно %d монет." % cost
        return
    coins -= cost
    sprinkler_level += 1
    message.text = "Поливалка улучшена! Уровень %d." % sprinkler_level
    _save_game()
    _refresh()

func _upgrade_tractor() -> void:
    var cost := 30 * (tractor_level + 1)
    if coins < cost:
        message.text = "Для трактора нужно %d монет." % cost
        return
    coins -= cost
    tractor_level += 1
    message.text = "Трактор улучшен! Уровень %d." % tractor_level
    _save_game()
    _refresh()

func _upgrade_planter() -> void:
    var cost := 40 * (planter_level + 1)
    if coins < cost:
        message.text = "Для сеялки нужно %d монет." % cost
        return
    coins -= cost
    planter_level += 1
    message.text = "Автопосадка: уровень %d." % planter_level
    _save_game()
    _refresh()

func _plant_next_plot() -> void:
    var i := planter_index % plots.size()
    planter_index += 1
    if plots[i] != 0:
        return
    if seeds == 0:
        if coins < 5:
            return
        coins -= 5
        seeds += 3
    seeds -= 1
    plots[i] = 1
    grown_at[i] = int(Time.get_unix_time_from_system()) + 15
    _save_game()

func _current_day() -> int:
    return int(Time.get_unix_time_from_system() / 86400.0)

func _upgrade_soil() -> void:
    var cost := 35 * (soil_level + 1)
    if coins < cost:
        message.text = "Для улучшения почвы нужно %d монет." % cost
        return
    coins -= cost
    soil_level += 1
    message.text = "Почва улучшена! Урожай дороже."
    _save_game()
    _refresh()

func _activate_rain() -> void:
    var now := int(Time.get_unix_time_from_system())
    if now < rain_cooldown_until:
        message.text = "Дождь снова доступен через %d сек." % (rain_cooldown_until - now)
        return
    rain_until = now + 30
    rain_cooldown_until = now + 180
    message.text = "Дождь включён на 30 секунд!"
    _save_game()
    _refresh()

func _gift() -> void:
    var day := _current_day()
    if last_gift_day == day:
        message.text = "Сегодня подарок уже получен."
        return
    last_gift_day = day
    coins += 3
    message.text = "Подарок получен!"
    _save_game()
    _refresh()

func _refresh() -> void:
    stats.text = "%d монет  |  %d семян  |  Урожай: %d" % [coins, seeds, harvest_count]
    upgrade_button.text = "Улучшить урожай: %d монет (до +%d)" % [profit_level * 25, 4 + profit_level]
    sprinkler_button.text = "Поливалка ур.%d — улучшить за %d" % [sprinkler_level, 20 * (sprinkler_level + 1)]
    tractor_button.text = "Трактор ур.%d — улучшить за %d" % [tractor_level, 30 * (tractor_level + 1)]
    planter_button.text = "Автопосадка ур.%d — улучшить за %d" % [planter_level, 40 * (planter_level + 1)]
    soil_button.text = "Почва ур.%d — улучшить за %d" % [soil_level, 35 * (soil_level + 1)]
    var rain_now := int(Time.get_unix_time_from_system())
    if rain_now < rain_until:
        rain_button.text = "Дождь идёт: %d сек." % (rain_until - rain_now)
    elif rain_now < rain_cooldown_until:
        rain_button.text = "Дождь: ожидание %d сек." % (rain_cooldown_until - rain_now)
    else:
        rain_button.text = "Включить дождь на 30 секунд"
    var now := int(Time.get_unix_time_from_system())
    var water_target := water_index % plots.size()
    var tractor_target := harvest_index % plots.size()
    var planter_target := planter_index % plots.size()
    route_label.text = "Маршрут: полив %s  |  сбор %s  |  посев %s" % [
        str(water_target + 1) if sprinkler_level > 0 else "выкл",
        str(tractor_target + 1) if tractor_level > 0 else "выкл",
        str(planter_target + 1) if planter_level > 0 else "выкл"
    ]
    for i in range(6):
        var plot_button := plot_buttons[i]
        var markers := ""
        if sprinkler_level > 0 and i == water_target:
            markers += "💧"
        if tractor_level > 0 and i == tractor_target:
            markers += "🚜"
        if planter_level > 0 and i == planter_target:
            markers += "🌾"
        if plots[i] == 0:
            _style_button(plot_button, Color("#a46b3e"), Color("#754522"))
            crop_icons[i].text = "%s🟫🌱" % markers
            crop_captions[i].text = "Грядка %d · Посадить" % (i + 1)
        elif now >= grown_at[i]:
            _style_button(plot_button, Color("#e9ad36"), Color("#ad6a1f"))
            plot_buttons[i].text = "%s 🥕 ГОТОВО!\nСобрать +%d монет" % [markers, (3 + profit_level) * (1 + sprinkler_level)]
        else:
            _style_button(plot_button, Color("#4f9a55"), Color("#2c6835"))
            crop_icons[i].text = "%s🌿🌻" % markers
            crop_captions[i].text = "Растёт · %d сек." % maxi(0, grown_at[i] - now)

func _save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_var({"coins": coins, "seeds": seeds, "plots": plots, "grown_at": grown_at, "last_gift_day": last_gift_day, "harvest_count": harvest_count, "profit_level": profit_level, "sprinkler_level": sprinkler_level, "tractor_level": tractor_level, "planter_level": planter_level, "soil_level": soil_level, "rain_until": rain_until, "rain_cooldown_until": rain_cooldown_until})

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
        harvest_count = maxi(0, int(data.get("harvest_count", 0)))
        profit_level = maxi(1, int(data.get("profit_level", 1)))
        sprinkler_level = maxi(0, int(data.get("sprinkler_level", 0)))
        tractor_level = maxi(0, int(data.get("tractor_level", 0)))
        planter_level = maxi(0, int(data.get("planter_level", 0)))
        soil_level = maxi(0, int(data.get("soil_level", 0)))
        rain_until = int(data.get("rain_until", 0))
        rain_cooldown_until = int(data.get("rain_cooldown_until", 0))
