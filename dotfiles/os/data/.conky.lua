function conky_show_charging_status(battery_short)
	battery_short_string = conky_parse(battery_short)

	status = string.sub(battery_short_string, 1, 1)

	if (status == "D")
	then
		return "U"
	else
		return "P"
	end
end