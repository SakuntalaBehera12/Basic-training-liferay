function conky_show_battery_status(battery_short)
	battery_short_string = conky_parse(battery_short)

	return string.sub(battery_short_string, 1, 1)
end