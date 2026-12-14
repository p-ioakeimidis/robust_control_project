load('Assignment_Data_SC42145_2026.mat');

% First input: blade pitch. First output: generator speed.
G = -ss(A, B(:,1), C(1,:), D(1,1));

figure;
bode(G);
grid on;

figure;
pzmap(G);
grid on;

p = pole(G);
z = zero(G);
[wn, zeta,p] = damp(G);

% Create one combined table
Location = [p; z];
Type = [repmat("Pole", length(p), 1);
    repmat("Zero", length(z), 1)];

NaturalFrequency = [wn; abs(z)];
DampingRatio = [zeta; NaN(length(z), 1)];

Results = table(Type, Location, NaturalFrequency, DampingRatio);
disp(Results);

%Q1.3
s = tf('s');
G = -FWT(1,1);       % Blade pitch to generator speed, with assignment sign
K = 6 + 0.7/s;
L = G*K;

simWind(FWT, K, 'step');
figure;
bode(L);
grid on;

m = allmargin(L);
wc = sort(m.PMFrequency)


% Q1.4
Gd = -FWT(1,3);  % Wind disturbance -> Generator speed, without control

S = feedback(1, G*K);
Gd_CL = minreal(S*Gd);  % Wind disturbance -> Generator speed, with control
Ms = norm(S,inf);
fprintf('Peak sensitivity Ms = %.3f\n', Ms);

figure;
bode(Gd, Gd_CL);
grid on;
legend('Without control','With control');
