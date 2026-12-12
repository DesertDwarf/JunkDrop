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
        self.env.run("DeleteLimit = 1")
        out = self.env.cmd("all")
        self.assertEqual(self.deleted(), "Fang")
        self.assertIn("Deleted [Fang]", out)
        self.assertNotIn("Deleted [Claw]", out)
        self.assertIn("would not delete [Claw]", out)
        self.assertNotIn("[Pelt]", out)
        self.assertFalse(self.env.ev("CursorHasItem()"))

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
