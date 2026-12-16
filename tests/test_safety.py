"""Guards around the delete itself: which bags, which stack, and what is on the cursor."""
import unittest

from harness import Env

GREYS = [("Fang", 0, 5, 1, 15), ("Claw", 0, 7, 1, 15), ("Pelt", 0, 9, 1, 15)]


class Bags(unittest.TestCase):
    def last_bag(self, constants):
        return Env(setup="Constants = { InventoryConstants = { %s } }" % constants).ev("NS.LastBag")

    def test_classic_era_stops_before_the_bank_even_though_its_enum_names_a_reagent_bag(self):
        self.assertEqual(self.last_bag("NumBagSlots = 4"), 4)

    def test_retail_and_forever_include_the_reagent_bag(self):
        self.assertEqual(self.last_bag("NumBagSlots = 4, NumReagentBagSlots = 1"), 5)


class Deleting(unittest.TestCase):
    def setUp(self):
        self.env = Env()
        self.env.run("ResetState()")
        self.env.bag(GREYS)
        self.env.set(AckDrop=True, AckAll=True)

    def deleted(self):
        return self.env.ev("table.concat(Deleted, ',')")

    def test_a_held_item_stops_everything(self):
        self.env.run("HoldItem(3)")
        out = self.env.cmd("")
        self.assertEqual(self.deleted(), "")
        self.assertIn("Put down the item", out)
        self.assertTrue(self.env.ev("CursorHasItem()"), "the player's item stays on the cursor")

    def test_a_locked_slot_is_skipped(self):
        self.env.run("Locked[1] = true")
        out = self.env.cmd("2")
        self.assertEqual(self.deleted(), "Claw")
        self.assertIn("Skipped [Fang]", out)

    def test_a_refused_delete_puts_the_item_back_stops_and_reports_only_real_deletes(self):
        self.env.run("DeleteLimit = 0")
        out = self.env.cmd("all")
        self.assertEqual(self.deleted(), "")
        self.assertNotIn("Deleted [", out)
        self.assertIn("would not delete [Fang]", out)
        self.assertNotIn("[Claw]", out)
        self.assertEqual(self.env.ev("#Popups"), 0, "no offer of the next stack after a refusal")
        self.assertFalse(self.env.ev("CursorHasItem()"))

    def test_each_click_deletes_one_stack_and_offers_the_next(self):
        out = self.env.cmd("all")
        self.assertEqual(self.deleted(), "Fang")
        self.assertNotIn("would not delete", out)
        self.assertEqual(self.env.ev("Popups[1].which"), "JUNKDROP_NEXT")
        self.assertIn("[Claw] x1", self.env.ev("Popups[1].text"))
        self.assertIn("one delete per click", self.env.ev("Popups[1].text"))
        self.env.delete_the_rest()
        self.assertEqual(self.deleted(), "Fang,Claw,Pelt")
        self.assertEqual(self.env.ev("#Popups"), 2)
        self.assertNotIn("one delete per click", self.env.ev("Popups[2].text"), "explained once")

    def test_stopping_keeps_the_rest(self):
        self.env.cmd("all")
        self.assertIsNone(self.env.ev("StaticPopupDialogs.JUNKDROP_NEXT.OnCancel"))
        self.assertEqual(self.deleted(), "Fang")

    def test_a_single_stack_asks_nothing_more(self):
        self.env.cmd("")
        self.assertEqual(self.env.ev("#Popups"), 0)

    def test_a_stack_that_grew_while_the_window_was_open_is_kept(self):
        self.env.set(ConfirmClick=True)
        self.env.run("LDB.OnClick(nil, 'LeftButton')")
        self.env.run("bag[1][4] = 5")
        self.env.run("StaticPopupDialogs.JUNKDROP_CONFIRM.OnAccept(nil, Popups[1].data)")
        self.assertEqual(self.deleted(), "")

    def test_the_bar_confirmation_deletes_the_stack_it_named(self):
        self.env.set(ConfirmClick=True, AckDrop=False)
        self.env.run("LDB.OnClick(nil, 'LeftButton')")
        self.env.bag(GREYS + [("Tooth", 0, 1, 1, 15)])  # something cheaper arrives
        self.env.run("StaticPopupDialogs.JUNKDROP_CONFIRM.OnAccept(nil, Popups[1].data)")
        self.assertEqual(self.deleted(), "Fang")
        self.assertEqual(self.env.ev("#Popups"), 1, "no second warning on top of the confirmation")


if __name__ == "__main__":
    unittest.main()


class NeverDropBox(unittest.TestCase):
    def test_escape_throws_away_what_was_typed(self):
        env = Env()
        env.run("ResetState()")
        env.set(Protect="knife")
        env.cmd("options")
        env.run("OptionsWindow.FilterBox:SetText('knife, fishing pole')")
        env.run("OptionsWindow.FilterBox._OnEscapePressed(OptionsWindow.FilterBox)")
        self.assertEqual(env.ev("OptionsWindow.FilterBox._text"), "knife")
        self.assertEqual(env.ev("NS.Get('Protect')"), "knife")


class Feedback(unittest.TestCase):
    def setUp(self):
        self.env = Env()
        self.env.run("ResetState()")
        self.env.bag([("Linen Cloth", 1, 5, 20, 7)])  # nothing that qualifies

    def test_a_typed_command_and_a_bar_click_say_when_there_is_nothing_to_delete(self):
        self.assertIn("anything to delete", self.env.cmd(""))
        self.env.run("LDB.OnClick(nil, 'LeftButton')")
        self.assertIn("anything to delete", self.env.ev("FlushChat()"))

    def test_the_loot_button_counts_the_stacks_it_is_for(self):
        self.env.bag([("Fang", 0, 5, 1, 15), ("Claw", 0, 7, 1, 15)])  # no free slot
        self.env.run("SetLoot({ { name = 'Gem', quality = 2, price = 90 }, { name = 'Ring', quality = 3, price = 80 } })")
        self.env.run("NS.RefreshLoot(); FireEvent('LOOT_OPENED')")
        self.assertEqual(self.env.ev("LootNote.DropButton._text"), "Delete the 2 suggested items")
        self.assertTrue(self.env.ev("LootNote._clamped == true"), "kept on screen")
