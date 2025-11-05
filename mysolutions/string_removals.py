a=0
d={}
for c in input():a,d[c]=(a*2-d.get(c,-1))%(10**9+7),a
print(a)