DIRS = [(0, 1), (1, 0), (-1, 0), (0, -1)]
def p(g):
    H = len(g)
    W = len(g[0])
    for i in range(H):
        for j in range(W):
            # bfs or dfs?

            # queue = []
            # def dfs(i, j):
            #     if 0 <= i and i < H and 0 <= j and j < W and g[i][j] > 0 and (i, j) not in queue:
            #         queue.append((i, j))
            #         for di, dj in DIRS:
            #             dfs(i+di, j+dj)
            # dfs(i, j)

            queue = [(i, j)] * (g[i][j] > 0)
            k = 0
            while k < len(queue):
                for di, dj in DIRS:
                    ni = queue[k][0]+di
                    nj = queue[k][1]+dj
                    if 0 <= ni and ni < H and 0 <= nj and nj < W and g[ni][nj] > 0 and (ni, nj) not in queue:
                        queue.append((ni, nj))
                k += 1
            
            for ii, jj in queue:
                g[ii][jj] = 5-len(queue)
    return g