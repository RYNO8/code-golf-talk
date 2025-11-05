def p(g,a=99):
 def k(i,j):
  if 0<=i<10>j>=0<g[i][j]:g[i][j]=-1;k(i-1,j),k(i+1,j),k(i,j-1),k(i,j+1)
 k(a//10,a%10);G=str(g);return-a*g or p(eval(G.replace("-1",str(5-G.count("-1")))),a-1)