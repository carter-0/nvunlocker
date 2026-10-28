import unittest
from ss0_api import Session, STOCK, TEST

class Fake:
    restore=Session.restore
    def __init__(self,value,accept=True):self.value=value;self.writes=[];self.accept=accept
    def read(self,label):return self.value
    def operation(self,*,write,label):
        self.writes.append(write)
        if self.accept:self.value=write

class Tests(unittest.TestCase):
    def test_forced_restore_even_if_read_view_stock(self):
        s=Fake(STOCK);self.assertEqual(s.restore(force=True),STOCK);self.assertEqual(s.writes,[STOCK])
    def test_restore_changed_view(self):
        s=Fake(TEST);self.assertEqual(s.restore(force=True),STOCK);self.assertEqual(s.writes,[STOCK])
    def test_no_attempt_and_stock_no_write(self):
        s=Fake(STOCK);self.assertEqual(s.restore(),STOCK);self.assertEqual(s.writes,[])
    def test_unknown_value_refuses(self):
        s=Fake(0x1234)
        with self.assertRaises(RuntimeError):s.restore(force=True)
        self.assertEqual(s.writes,[])
    def test_failed_restore_rejected(self):
        s=Fake(TEST,False)
        with self.assertRaises(RuntimeError):s.restore(force=True)
    def test_forced_restore_attempted_after_read_error(self):
        class FailedFirstRead(Fake):
            def read(self,label):
                if not self.writes:raise RuntimeError('read failed')
                return self.value
        s=FailedFirstRead(TEST);self.assertEqual(s.restore(force=True),STOCK);self.assertEqual(s.writes,[STOCK])

if __name__=='__main__':unittest.main()
