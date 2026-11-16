load('Assignment_Data_SC42145_2026.mat');

% First input: blade pitch. First output: generator speed.
G = -ss(A, B(:,1), C(1,:), D(1,1));

figure;
bode(G);
grid on;

figure;
pzmap(G);
grid on;

p = pole(G)
z = zero(G)