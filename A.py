R=range(7)
def p(g,c=[0]*3):
 for i in R:
  for j in R:k=(i+j)%3;c[k]=c[k]or g[i][j]
 return[[c[(i+j)%3]for j in R]for i in R]