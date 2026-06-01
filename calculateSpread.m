function Delta = calculateSpread(fit, PF)
% calculateSpread: Calculates the spread (Delta) metric of a non-dominated set 'fit'
% relative to the true Pareto Front 'PF'.
%
% fit: popSize x M matrix of objective values
% PF: pfSize x M matrix of true Pareto front values

[N, M] = size(fit);
if N < 2
    Delta = 1; % worst spread
    return;
end

if isempty(PF)
    Delta = NaN;
    return;
end

if M == 2
    % Sort fit by first objective
    fit = sortrows(fit, 1);
    
    % Find extreme points of PF
    PF_sorted = sortrows(PF, 1);
    e1 = PF_sorted(1, :);
    e2 = PF_sorted(end, :);
    
    % Distances of boundary solutions to extreme points of PF
    df = norm(fit(1, :) - e1, 2);
    dl = norm(fit(end, :) - e2, 2);
    
    % Distances between consecutive points in the obtained front
    d = zeros(N-1, 1);
    for i = 1:(N-1)
        d(i) = norm(fit(i, :) - fit(i+1, :), 2);
    end
    
    d_mean = mean(d);
    Delta = (df + dl + sum(abs(d - d_mean))) / (df + dl + (N-1)*d_mean);
else
    % For M >= 3, use generalized spread
    % Find extreme points of PF (points that minimize each objective)
    num_extremes = M;
    e = zeros(num_extremes, M);
    for k = 1:M
        [~, idx] = min(PF(:, k));
        e(k, :) = PF(idx, :);
    end
    
    % Calculate distance from each extreme point to the obtained front
    d_extreme = zeros(num_extremes, 1);
    for k = 1:num_extremes
        dists = zeros(N, 1);
        for i = 1:N
            dists(i) = norm(fit(i, :) - e(k, :), 2);
        end
        d_extreme(k) = min(dists);
    end
    
    % Calculate distance of each point to its nearest neighbor
    d = zeros(N, 1);
    for i = 1:N
        dists = zeros(N, 1);
        for j = 1:N
            if i == j
                dists(j) = Inf;
            else
                dists(j) = norm(fit(i, :) - fit(j, :), 2);
            end
        end
        d(i) = min(dists);
    end
    
    d_mean = mean(d);
    Delta = (sum(d_extreme) + sum(abs(d - d_mean))) / (sum(d_extreme) + N * d_mean);
end

end
