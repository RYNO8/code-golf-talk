p=lambda g,r=range(7):[[max(sum(g,[])[(i+j)%3::3])for j in r]for i in r]
p=lambda m:[*zip(*[(max(sum(m,m)[i::3])for i in[7,8,9]*17)]*7)]
