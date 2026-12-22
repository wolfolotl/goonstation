// catering pan
/obj/item/cateringpan
	name = "catering pan"
	desc = "A deep-bottomed metal pan. You could cook up a lot of food at once with this. <br>"
	icon = 'icons/obj/foodndrink/food_cateringpan_48x32.dmi'
	icon_state = "pan"
	// inhand_image_icon = 'icons/obj/soup_pot.dmi' INHANDS WIP
	// item_state = "souppot"
	two_handed = 1
	flags = TABLEPASS
	w_class = W_CLASS_HUGE
	var/current_dish = null // for knowing what we're serving. important for overlays
	var/dish_name = null // handles strings where current_dish can't
	var/servings = 0 // max is 8, minimum is 0. shouldn't be going below 0
	var/yuckiness = 0 // for washing mechanics. low capped at 0, unsavlageable at 5. lower = less yucky
	var/food_quality = 0 // set when cooking I hope
	var/image/dish = 'icons/obj/foodndrink/food_cateringpan_48x32.dmi'

	New()
		. = ..()
		if (!dish)
			dish = src.icon
		src.update_pan()

	proc/update_pan()
		if (!src.current_dish) // no current dish means no overlay regardless of servings... though no current dish should mean no servings either
			src.dish_name = null
			ClearSpecificOverlays("dish")
			return
		else if (src.servings == 8)
			SafeGetOverlayImage("dish", src.icon, "[src.current_dish]-full")
		else if (src.servings >= 6)
			SafeGetOverlayImage("dish", src.icon, "[src.current_dish]-most")
		else if (src.servings >= 3)
			SafeGetOverlayImage("dish", src.icon, "[src.current_dish]-half")
		else
			SafeGetOverlayImage("dish", src.icon, "[src.current_dish]-few")
		UpdateOverlays(dish, "dish")
		return

	proc/clean_pan()
		if (src.yuckiness <= 0 || src.yuckiness >= 5) // too clean and too dirty text handled elsewhere
			return
		else
			src.yuckiness--
			return

	get_desc()
		if (!src.current_dish)
			. += "There's nothing in it."
		else if (src.servings != 1)
			. += "It's full of [src.dish_name]. There's [src.servings] portions left."
		else
			. += "It's full of [src.dish_name]. There's [src.servings] portion left."

		if (src.yuckiness >= 5)
			. += " The pan itself looks utterly revolting. No amount of washing could salvage this."
		else if (src.yuckiness >= 3)
			. += " The pan itself looks really filthy. It would take some deep cleaning to restore it."
		else if (src.yuckiness >= 2)
			. += " The pan itself is kind of grody. It could use a proper scrub."
		else if (src.yuckiness >= 1)
			. += " The pan itself is a little greasy. It might need a rinse."

	attackby(obj/item/W, mob/user)
		if (istype(W,/obj/item/cateringspoon))
			var/obj/item/cateringspoon/S = W
			if (!src.current_dish)
				boutput(user,SPAN_ALERT("<b>[src] is empty!"))
			else if (S.current_dish)
				boutput(user,SPAN_ALERT("<b>There's already a scoop of [S.dish_name] in the [S]!"))
			else
				S.current_dish = src.current_dish
				S.dish_name = src.dish_name
				S.yuckiness = src.yuckiness
				S.food_quality = src.food_quality
				src.servings--
				if (!src.servings)
					src.current_dish = null
					src.yuckiness++
				update_pan()
				S.update_spoon()
			return
		..()

// pan subtypes. each new dish will take one
	debug
		current_dish = "debug"
		dish_name = "debug"
		servings = 8

/obj/item/cateringspoon // kind of extraneous to have both this and the soup ladle but I'm scared of fucking up preexisting soup code
	name = "serving spoon"
	desc = "Used for scooping out portions from a catering pan."
	icon = 'icons/obj/foodndrink/food_cateringpan.dmi'
	icon_state = "spoon"
	var/current_dish = null // what are we scooping out?
	var/dish_name = null
	var/yuckiness = 0 // carries the yuckiness from the pan and uses it to make food worse if you don't wash that thing
	var/food_quality = 0
	var/image/dish = 'icons/obj/foodndrink/food_cateringpan.dmi'

	proc/update_spoon()
		if (!src.current_dish)
			src.dish_name = null
			src.yuckiness = 0
			src.food_quality = 0
			ClearSpecificOverlays("dish")
		else
			SafeGetOverlayImage("dish", src.icon, "[src.current_dish]")
			UpdateOverlays(dish, "dish")

	/* proc/create_scoop()  // first attempt at scoopin' code, unfinished
		var/obj/item/reagent_containers/food/snacks/cateringscoop/[src.current_dish]/S = new
		S.quality = (src.quality - src.yuckiness)

	afterattack(atom/target, mob/user)
		if (istype(x, /obj/item/plate))
			var/obj/item/plate/P = P
			if (!P.space_left)
				boutput(SPAN_ALERT("<b>[P] is too full to plate anything else!"))
				return
			else
				user.visible_message(SPAN_NOTICE("[user] [pick("slops", "sloshes", "mushes", "dumps", "pours", "spoons", "ladles", "splats", "dishes", "empties")] a scoop of [src.dish_name] onto the [P]."), SPAN_NOTICE("You [pick("slop", "slosh", "mush", "dump", "pour", "spoon", "ladle", "splat", "dish", "empty")] a scoop of [src.dish_name] onto the [P]."))
				// create new scoop on the plate, passing along dish type and quality
				// clear current_dish from serving spoon
				// update_spoon
	*/


/obj/item/reagent_containers/food/snacks/cateringscoop
	name = "base scoop"
	desc = "If you're reading this, file a bug report immediately."
	icon = 'icons/obj/foodndrink/food_cateringpan.dmi'
	icon_state = "scoop-debug"
	initial_volume = 30
	bites_left = 3
	heal_amt = 2

	debug
		name = "scoop of debug"
		desc = "A scoop of debugging! Yummers!!"
		icon_state = "scoop-debug"
		initial_reagents = list("love" = 15)
