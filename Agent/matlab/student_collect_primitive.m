function [q, T, valid] = student_collect_primitive(V, xTarget, n0, b0, c0, nf)
    
    q = zeros(1, 6);
    T = 0;
    valid = false;

    if V <= 0 || xTarget <= 0
        return;
    end
    
    T = xTarget / V;
    q = lat_coef_list(V, T, n0, b0, c0, nf);
    valid = true;
end