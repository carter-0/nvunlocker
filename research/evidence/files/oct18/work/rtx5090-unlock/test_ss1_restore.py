import unittest
from ss1_api import Session, STOCK, TEST


class FakeSession:
    restore=Session.restore
    def __init__(self,value,accept=True):self.value=value;self.writes=[];self.accept=accept
    def read(self,label):return self.value
    def operation(self,*,write,label):
        self.writes.append(write)
        if self.accept:self.value=write


class RestoreTests(unittest.TestCase):
    def test_already_stock_does_not_write(self):
        s=FakeSession(STOCK);self.assertEqual(s.restore(),STOCK);self.assertEqual(s.writes,[])
    def test_test_value_restores_exact_stock(self):
        s=FakeSession(TEST);self.assertEqual(s.restore(),STOCK);self.assertEqual(s.writes,[STOCK])
    def test_unexpected_value_refuses_write(self):
        s=FakeSession(0x1234)
        with self.assertRaisesRegex(RuntimeError,'unknown SS1 state'):s.restore()
        self.assertEqual(s.writes,[])
    def test_failed_restore_is_not_reported_successful(self):
        s=FakeSession(TEST,accept=False)
        with self.assertRaisesRegex(RuntimeError,'restoration failed'):s.restore()
        self.assertEqual(s.writes,[STOCK])


if __name__=='__main__':unittest.main()
