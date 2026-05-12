function W = multiAttentionW(x,y)
    w1 = pagemtimes(x,"ctranspose",y,"none");
    w2 = pagemtimes(x,"ctranspose",y2,"none");
    w3 = pagemtimes(x,"ctranspose",y3,"none");
    W = cat(3,w1,w2,w3);
end