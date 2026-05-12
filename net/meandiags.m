function v = meandiags(A)
    v(1) = mean(diag(A));
    for i = 1:height(A)-1
        v(i+1,1) = mean([diag(A,i);diag(A,-(height(A)-i))]);
    end
end