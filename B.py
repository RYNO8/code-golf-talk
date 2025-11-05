D = [(0, 1), (1, 0), (-1, 0), (0, -1)]
def p(g):
 def f(i, j):
  if 10>j>-1<i<10>5==g[i][j]:
   g[i][j]=9
   for x, y in D:f(i+x,j+y)
 for i in range(10):
  for j in range(10):
   f(i, j);N=str(g).count("9");g=eval(str(g).replace("9",str(5-N)))
 return g