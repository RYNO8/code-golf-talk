p=lambda m:[[v|3>>v+sum(c)*sum(r[1:-1])for _,*c,_,v in zip(*m,r)]for r in m]
p=lambda m:[[v or(sum(c)*sum(r[1:-1])<1)*3for _,*c,_,v in zip(*m,r)]for r in m]
p=lambda g,S=sorted:[[v or(S(r)[~2]*S(c)[~2]<1)*3for v,c in zip(r,zip(*g))]for r in g]
p=lambda g:[[c or({0}in[{*r[1:-1]},{*d[1:-1]}])*3for c,d in zip(r,zip(*g))]for r in g]