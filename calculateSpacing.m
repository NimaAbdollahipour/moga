function S = calculateSpacing(fit)
% calculateSpacing: Calculates the spacing (S) metric of a non-dominated set 'fit'
% which measures the distribution of solutions in the objective space.
%
% fit: popSize x M matrix of objective values

[popSize, M] = size(fit);
if popSize < 2
    S = 0;
    return;
end

d = zeros(popSize, 1);
for i = 1:popSize
    % Compute Manhattan distance to all other points
    dist = sum(abs(fit - fit(i, :)), 2);
    dist(i) = Inf; % exclude distance to itself
    d(i) = min(dist);
end

d_mean = mean(d);
S = sqrt(sum((d - d_mean).^2) / (popSize - 1));

end
