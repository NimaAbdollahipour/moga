function HV = calculateHV(fit, refPoint)
% calculateHV: Calculates the hypervolume of a non-dominated set 'fit'
% relative to a reference point 'refPoint' for minimization problems.
%
% fit: popSize x M matrix of objective values
% refPoint: 1 x M vector of reference point coordinates

% Defensive input validation
if nargin < 2
    error('calculateHV:NotEnoughInputs', 'Need both fit and refPoint inputs');
end

% Handle empty or invalid fit
if isempty(fit)
    HV = 0;
    return;
end

% Ensure fit is a 2D matrix
if ~ismatrix(fit)
    error('calculateHV:InvalidInput', 'fit must be a 2D matrix');
end

[popSize, M] = size(fit);
fprintf('DEBUG: calculateHV called with fit size [%d %d], refPoint size [%d]\n', popSize, M, numel(refPoint));

% Normalize refPoint to row vector
refPoint = reshape(refPoint, 1, []);

if popSize == 0
    HV = 0;
    return;
end

if numel(refPoint) ~= M
    error('calculateHV:DimensionMismatch', 'refPoint length (%d) does not match number of objectives (%d)', numel(refPoint), M);
end

% Only keep points that are no worse than refPoint in all objectives
keepMask = all(fit <= refPoint, 2);
fit = fit(keepMask, :);

if isempty(fit)
    HV = 0;
    return;
end

[popSize, M] = size(fit);

% Base cases
if M == 1
    HV = refPoint(1) - min(fit(:,1));
    if HV < 0
        HV = 0;
    end
    return;
end

if M == 2
    % Robust 2D hypervolume calculation
    fit = sortrows(fit, 1);
    % Filter monotonic decreasing second objective
    min_f2 = Inf;
    keep = false(size(fit,1),1);
    for i = 1:size(fit,1)
        if fit(i,2) < min_f2
            keep(i) = true;
            min_f2 = fit(i,2);
        end
    end
    fit = fit(keep, :);
    n = size(fit,1);
    if n == 0
        HV = 0;
        return;
    end

    HV = 0;
    u = [fit(:,1); refPoint(1)];
    for i = 1:n
        width = u(i+1) - u(i);
        if width > 0
            height = max(0, refPoint(2) - fit(i,2));
            HV = HV + width * height;
        end
    end
    return;
end

% For M >= 3, use recursive slices
% Sort by first objective
fit = sortrows(fit, 1);

% Get unique x-coordinates that are <= reference point
u = unique(fit(fit(:,1) <= refPoint(1), 1));
if isempty(u)
    HV = 0;
    return;
end

% Add reference point as the last boundary
u = [u; refPoint(1)];
HV = 0;

% Process each slice
for i = 1:(length(u)-1)
    % Skip zero-width slices
    if u(i+1) <= u(i)
        continue;
    end
    
    % Find points in this slice (x <= u(i+1))
    idx = fit(:,1) <= u(i+1);
    
    % For i>1, exclude points already counted in previous slices
    if i > 1
        idx = idx & (fit(:,1) > u(i));
    end
    
    if any(idx)
        % Extract subproblem (remove first objective)
        fit_sub = fit(idx, 2:end);
        refPoint_sub = refPoint(2:end);
        
        % Safety check before recursion
        if isempty(fit_sub)
            sub_HV = 0;
        elseif size(fit_sub, 2) ~= numel(refPoint_sub)
            warning('calculateHV:DimensionMismatch', ...
                'Skipping slice: fit_sub has %d objectives but refPoint has %d', ...
                size(fit_sub, 2), numel(refPoint_sub));
            sub_HV = 0;
        else
            % Recursive call
            sub_HV = calculateHV(fit_sub, refPoint_sub);
            
            % Ensure sub_HV is scalar
            if ~isscalar(sub_HV)
                warning('calculateHV:NonScalarReturn', 'sub_HV is not scalar, using 0');
                sub_HV = 0;
            end
        end
        
        % Add contribution of this slice
        HV = HV + (u(i+1) - u(i)) * sub_HV;
    end
end

% Final sanity check
if isnan(HV) || isinf(HV)
    warning('calculateHV:InvalidResult', 'HV is %f, setting to 0', HV);
    HV = 0;
end

end