/obj/machinery/suit_modifier
	name = "Hardsuit Modifier Unit"
	desc = "An industrial Suit Modifier Unit, to modifi your hardsuit."
	icon = 'icons/obj/suit_modifier/suit_modifier.dmi'
	icon_state = "suit_modifier"
	var/overlay_color = null
	var/list/unit_overlays = list()
	damage_deflection = 35

	anchored = TRUE
	density = FALSE

	var/opened = FALSE
	var/busy = FALSE

	var/recharge_coeff = 1

	var/obj/item/clothing/suit/space/suit = null

	var/list/modules_avalible = list(
		new /obj/item/rig_module/device/extinguisher(null),
		new /obj/item/rig_module/device/healthscanner(null),
		new /obj/item/rig_module/device/analyzer(null),
		new /obj/item/rig_module/device/science_tool(null),
		new /obj/item/rig_module/device/drill(null),
		new /obj/item/rig_module/device/anomaly_scanner(null),
		new /obj/item/rig_module/device/orescanner(null),
		new /obj/item/rig_module/device/rcd(null),
		new /obj/item/rig_module/chem_dispenser,
		new /obj/item/rig_module/chem_dispenser/combat(null),
		new /obj/item/rig_module/cooling_unit(null),
		new /obj/item/rig_module/teleporter_stabilizer(null),
		new /obj/item/rig_module/selfrepair(null),
		new /obj/item/rig_module/med_teleport(null),
		new /obj/item/rig_module/simple_ai(null),
		new /obj/item/rig_module/simple_ai/advanced(null),
		new /obj/item/rig_module/emp_shield(null),
		new /obj/item/rig_module/nuclear_generator(null),
		new /obj/item/rig_module/metalfoam_spray(null))

	var/list/cells_to_buy = list(
		new /obj/item/weapon/stock_parts/cell/high(null),
		new /obj/item/weapon/stock_parts/cell/super(null),
		new /obj/item/weapon/stock_parts/cell/hyper(null)
	)

	var/list/helmet_modules_to_buy = list(
		new /obj/item/holochip(null)
	)

	var/list/syndicate_modules_avalible = list(
		new /obj/item/rig_module/emp_shield/adv(null),
		new /obj/item/rig_module/mounted(null),
		new /obj/item/rig_module/grenade_launcher(null),
		new /obj/item/rig_module/syndiemmessage(null)
		)

	var/syndicate_modules_count = 2

/obj/machinery/suit_modifier/atom_init()
	. = ..()
	update_icon()

/obj/machinery/suit_modifier/update_icon()
	if(length(unit_overlays))
		cut_overlay(unit_overlays)
		LAZYCLEARLIST(unit_overlays)
	if(!(stat & (BROKEN | NOPOWER)))
		unit_overlays += mutable_appearance(icon = icon, icon_state = "suit_modifier_on")
		unit_overlays += mutable_appearance(icon = icon, icon_state = "light_on")
		if(!opened)
			unit_overlays += mutable_appearance(icon = icon, icon_state = "door_closed")
		if(opened && suit)
			unit_overlays += mutable_appearance(icon = icon, icon_state = "suit")
	else
		icon_state = "suit_modifier_broken"
		if(overlay_color)
			var/mutable_appearance/unit_color = null
			unit_color = mutable_appearance(icon = icon, icon_state = "suit_modifier_broken_color")
			unit_color.color = overlay_color
			unit_overlays += unit_color
	add_overlay(unit_overlays)

/obj/machinery/suit_modifier/proc/eject_suit()
	if(!suit)
		return
	else
		suit.forceMove(get_turf(src))
		suit = null
		update_icon()
		return

/obj/machinery/suit_modifier/proc/speak(message)
	if((stat & NOPOWER) || !message)
		return
	audible_message("<span class='game say'><span class='name'>[src]</span> beeps, \"[message]\"</span>", runechat_msg = TRUE)

/obj/machinery/suit_modifier/proc/repair(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	var/power_used = 10000
	while(hardsuit.breaches.len)
		hardsuit.repair_breaches(BRUTE, power_used, user, stop_messages = TRUE)
		hardsuit.repair_breaches(BURN,  power_used, user, stop_messages = TRUE)
	var/list/modules = hardsuit.installed_modules
	for(var/obj/item/rig_module/module in modules)
		if(module.damage > MODULE_NO_DAMAGE)
			module.damage = MODULE_NO_DAMAGE
	speak("Hardsuit and internal modules successful repaired.")

/obj/machinery/suit_modifier/proc/to_install_syndi_module(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	for(var/atom/selectModule as anything in syndicate_modules_avalible)
		syndicate_modules_avalible[selectModule] = image(icon = selectModule.icon, icon_state = selectModule.icon_state)

	var/obj/item/rig_module/to_install_module = show_radial_menu(user, src, syndicate_modules_avalible, require_near = TRUE, tooltips = TRUE)

	if(!to_install_module)
		return
	else if(hardsuit.can_install(to_install_module))
		to_install_module.installed(hardsuit)
	else if(hardsuit.detach_module(user, hardsuit.installed_modules, src))
		to_install_module.installed(hardsuit)
	else
		return

	syndicate_modules_count--
	if(prob(15))
		speak("Whiskey. Echo. Whiskey.")
		sleep(2 SECOND)
		speak("Lima. Alpha. Delta.")

/obj/machinery/suit_modifier/proc/buy_module(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	for(var/atom/selectModule as anything in modules_avalible)
		modules_avalible[selectModule] = image(icon = selectModule.icon, icon_state = selectModule.icon_state)

	var/obj/item/rig_module/to_buy_module = show_radial_menu(user, src, modules_avalible, require_near = TRUE, tooltips = TRUE)

	if(!to_buy_module)
		return
	else if(hardsuit.can_install(to_buy_module))
		to_buy_module.installed(hardsuit)
	else
		hardsuit.detach_module(user, hardsuit.installed_modules, src)
		to_buy_module.installed(hardsuit)

/obj/machinery/suit_modifier/proc/modify_race(obj/item/clothing/suit/space/rig, atom/target_species)
	speak("Selected [target_species] modkit.")
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	hardsuit.refit_for_species(target_species)
	hardsuit.helmet.refit_for_species(target_species)

/obj/machinery/suit_modifier/proc/select_race(obj/item/I, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = I
	var/list/modify_select = list()
	var/list/species_available = hardsuit.sprite_sheets_refit
	species_available.Remove(DIONA)
	if(emagged && prob(10))
		speak("You`re one ugly motherfucker.")
	else
		speak("You're the only cute user!")
	for(var/species in species_available)
		var/icon_path = hardsuit.sprite_sheets_obj[species]
		modify_select[species] += image(icon = icon_path, icon_state = I.icon_state)

	var/to_modify = show_radial_menu(user, src, modify_select, require_near = TRUE, tooltips = TRUE)
	switch(to_modify)
		if("Human")
			modify_race(hardsuit, HUMAN)
		if("Skrell")
			modify_race(hardsuit, SKRELL)
		if("Tajaran")
			modify_race(hardsuit, TAJARAN)
		if("Unathi")
			modify_race(hardsuit, UNATHI)
		if("Vox")
			modify_race(hardsuit, VOX)

/obj/machinery/suit_modifier/proc/buy_new_cell(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	var/obj/item/weapon/stock_parts/cell/cell = hardsuit.cell
	for(var/atom/select_cell as anything in cells_to_buy)
		cells_to_buy[select_cell] = image(icon = select_cell.icon, icon_state = select_cell.icon_state)

	speak("Choose wisely!")
	var/choose = show_radial_menu(user, src, cells_to_buy, require_near = TRUE, tooltips = TRUE)
	if(!choose)
		return
	if(cell)
		hardsuit.detach_cell(user)
		speak("Old [cell] successful uninstalled!")
	cell = new choose
	sleep(2 SECOND)
	speak("New [cell] successful installed!")

/obj/machinery/suit_modifier/proc/charge_cell(obj/item/I, mob/user)
	var/obj/item/weapon/stock_parts/cell/charging = I
	if(stat & (BROKEN | NOPOWER))
		to_chat(user, "[src] is not operational.")
		return
	if(emagged && prob(10))
		speak("When you only have a hammer in your hands, then everything around you turns into nails.")
		sleep(3 SECOND)

	if(charging.charge < charging.maxcharge)
		while(charging.charge != charging.maxcharge)
			var/power_used = 100000
			power_used = charging.give(recharge_coeff*power_used*CELLRATE)
			use_power(power_used)
			sleep(1 SECOND)
		speak("[charging] charged!")
	else
		speak("[charging] already have maximum charge.")

/obj/machinery/suit_modifier/proc/show_cell(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	var/obj/item/weapon/stock_parts/cell/cell = hardsuit.cell
	var/list/menu = list()
	if(cell)
		menu += list("Charge Cell"  = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_charge") )
	menu += list("Buy New Cell"     = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_buy"))

	var/choose = show_radial_menu(user, src, menu, require_near = TRUE, tooltips = TRUE)

	switch(choose)
		if("Charge Cell")
			charge_cell(cell, user)
		if("Buy New Cell")
			buy_new_cell(hardsuit, user)

/obj/machinery/suit_modifier/proc/buy_holochip(obj/H, mob/user)
	var/obj/item/clothing/head/helmet/space/rig/helmet = H
	helmet.holochip = new /obj/item/holochip(helmet)
	helmet.holochip.holder = helmet

/obj/machinery/suit_modifier/proc/show_helmet(obj/item/clothing/suit/space/rig, mob/user)
	var/list/menu = list()
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	var/obj/item/clothing/head/helmet/space/rig/helmet = hardsuit.helmet
	if(!helmet.holochip)
		menu += list("Holochip" = image(icon = 'icons/holomaps/holochips.dmi', icon_state = "holochip"))
	else
		speak("Sad news! We haven't new modules to install in your helmet!")

	var/choose = show_radial_menu(user, src, menu, require_near = TRUE, tooltips = TRUE)
	switch(choose)
		if("Holochip")
			buy_holochip(helmet, user)

/obj/machinery/suit_modifier/proc/show_menu(obj/item/clothing/suit/space/rig, mob/user)
	var/obj/item/clothing/suit/space/rig/hardsuit = rig
	var/list/menu = list()
	var/obj/item/clothing/head/helmet/space/rig/helmet = hardsuit.helmet
	var/obj/item/weapon/stock_parts/cell/cell = hardsuit.cell
	menu 	 += list("Helmet Modules"  = image(icon = helmet.icon, 				   icon_state = helmet.icon_state))
	menu 	 += list("Suit Race"       = image(icon = suit.icon, icon_state = suit.icon_state))
	menu 	 += list("Cell"  		   = image(icon = cell.icon, 				   icon_state = cell.icon_state) )
	menu 	 += list("Suit Modules"    = image(icon = 'icons/obj/rig_modules.dmi', icon_state = "IIS"))
	if(emagged && syndicate_modules_count)
		menu += list("Sundicate Gifts" = image(icon = 'icons/obj/rig_modules.dmi', icon_state = "stamp"))
	menu 	 += list("Repair Suit" 	   = image(icon = 'icons/hud/radial.dmi', 	   icon_state = "radial_repair"))
	var/choose = show_radial_menu(user, src, menu, require_near = TRUE, tooltips = TRUE)

	if(emagged && prob(25))
		speak("Who do you need to kill next?")
	switch(choose)
		if("Suit Race")
			select_race(hardsuit, user)
		if("Cell")
			show_cell(hardsuit, user)
		if("Helmet Modules")
			show_helmet(hardsuit, user)
		if("Suit Modules")
			buy_module(hardsuit, user)
		if("Sundicate Gifts")
			to_install_syndi_module(hardsuit, user)
		if("Repair Suit")
			repair(hardsuit, user)

/obj/machinery/suit_modifier/proc/put_in_modifier(obj/item/I, mob/user)
	if(opened)
		if(ishardsuit(I))
			var/obj/item/clothing/suit/space/rig/hardsuit = I
			if(suit)
				to_chat(user, "<span class ='succsess'>The unit already contains a hardsuit.</span>")
				return
			to_chat(user, "You load the [hardsuit.name] into the modifi unit.")
			user.drop_from_inventory(hardsuit, src)
			suit = hardsuit
		update_icon()

/obj/machinery/suit_modifier/proc/open()
	opened = TRUE
	busy = TRUE
	playsound()
	update_icon()
	var/image/I = image(icon = icon, loc = src, icon_state = "door_opening")
	flick_overlay_view(I, src, 1 SECONDS)
	sleep(1 SECOND)
	busy = FALSE

/obj/machinery/suit_modifier/proc/close()
	opened = FALSE
	busy = TRUE
	playsound()
	var/image/I = image(icon = icon, loc = src, icon_state = "door_closing")
	flick_overlay_view(I, src, 1 SECONDS)
	sleep(1 SECOND)
	update_icon()
	busy = FALSE

/obj/machinery/suit_modifier/interact(mob/user, obj/item/I)
	..()
	if(busy)
		return FALSE
	var/list/options = list()
	if(suit)
		options += list("Modify" = mutable_appearance(icon = "icons/hud/radial.dmi", icon_state = "radial_mod"),
						"Eject suit" = mutable_appearance(icon = suit.icon, icon_state = suit.icon_state))
	if(opened)
		options += list("Close Unit" = mutable_appearance(icon = "icons/hud/radial.dmi", icon_state = "radial_lock"))
	else
		options += list("Open Unit" = mutable_appearance(icon = "icons/hud/radial.dmi", icon_state = "radial_unlock"))

	var/choose = show_radial_menu(user, src, options, require_near = TRUE, tooltips = FALSE)
	switch(choose)
		if("Modify")
			show_menu(suit, user)
		if("Eject suit")
			eject_suit()
		if("Open Unit")
			open()
		if("Close Unit")
			close()

/obj/machinery/suit_modifier/attackby(obj/item/I, mob/user)
	if(stat & BROKEN)
		to_chat(usr, "<span class ='danger'>The unit is not operational.</span>")
		return FALSE
	if(!opened)
		return
	if(ishardsuit(I))
		put_in_modifier(I, user)

/obj/machinery/suit_modifier/emag_act(mob/user)
	if(emagged)
		return FALSE
	var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
	s.set_up(5, 1, src)
	s.start()
	emagged = TRUE
	speak("bzz... I... Am... Robot!")
	flick_overlay_view(image(icon = 'icons/obj/suit_modifier/suit_modifier.dmi', icon_state = "light_denied"), src.loc, 3 SECONDS)
	return TRUE
