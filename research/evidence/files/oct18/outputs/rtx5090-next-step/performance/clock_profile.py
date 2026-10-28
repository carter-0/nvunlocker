#!/usr/bin/env python3
"""Measured clock profiles for this RTX5090/R580 VM; tensor unlock stays separate."""
import argparse
import json
import struct
import sys

sys.path.insert(1,'/root/tensor-unlock/pmu-unlock')
from clock_domains import Clocks

PROFILES={
    'default': {1:0,2:0,16:0},
    'balanced': {1:300,2:0,16:1500},
    'memory': {1:0,2:0,16:3000},
    'fast': {1:300,2:150,16:3000},
}
ap=argparse.ArgumentParser(description=__doc__)
ap.add_argument('profile',choices=['status',*PROFILES])
args=ap.parse_args()
c=Clocks()
try:
    before=c.control()
    if args.profile!='status':
        modified=bytearray(before)
        for mask,mhz in PROFILES[args.profile].items():
            idx,kind=c.domains[mask]
            assert kind==0x10, 'Unexpected clock-domain layout'
            info=0x30+idx*0x150;ctrl=0x3c+idx*0x3c
            lo,hi=struct.unpack_from('<hi',c.info,info+0x26)
            assert lo<=mhz<=hi
            # Preserve every voltage request and all unrelated domain fields.
            modified[ctrl+8]=0
            struct.pack_into('<i',modified,ctrl+12,mhz*1000)
        try:
            c.call(0x2080d01c,modified)
            assert c.control()==modified, 'Clock control readback differs'
        except BaseException:
            c.call(0x2080d01c,before)
            raise
    after=c.control()
    print(json.dumps({'profile':args.profile,'frequency_offsets_mhz':{
        {1:'core',2:'xbar',16:'memory'}[mask]:
        struct.unpack_from('<i',after,0x3c+c.domains[mask][0]*0x3c+12)[0]/1000
        for mask in (1,2,16)}},indent=2))
finally:
    c.close()
