import sys, collections, struct
d=open(sys.argv[1],'rb').read()
# header: reset_index (size_t), num_programs (size_t), epoch (size_t)
ri,n,ep=struct.unpack('<QQQ',d[:24]); soup=d[24:]
progs=[soup[i*64:(i+1)*64] for i in range(n)]
c=collections.Counter(progs)
print('epoch',ep,'programs',n,'distinct',len(c))
ops=set(b'<>{}-+.,[]')
for p,k in c.most_common(3):
    s=''.join(chr(b) if b in ops else ('0' if b==0 else '·') for b in p)
    print(f'{k:6d} ({100*k/n:.1f}%)  {s}')
