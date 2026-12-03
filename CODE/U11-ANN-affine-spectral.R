## ----set-lecture-number,echo=FALSE--------------------------------------------
lecture_number = "U11"


## ----set-options,echo=FALSE,warning=FALSE,message=FALSE-----------------------
# Source the code common to all lectures
source("common-code.R")


## ----set-slide-background,echo=FALSE,results='asis'---------------------------
# Are we plotting for a dark background? Setting is in common-code.R, but
# cat command must run here.
cat(input_setup)


## ----plot-activations,echo=FALSE,fig.width=8,fig.height=4.5-------------------
z_vals = seq(-4, 4, length.out = 500)
par(mfrow = c(2, 2), mar = c(3.5, 3.5, 2.2, 1), mgp = c(2, 0.7, 0))

# Step
plot(z_vals, ifelse(z_vals > 0, 1, 0), type = "l", lwd = 3, col = "dodgerblue4",
     xlab = "z", ylab = expression(sigma(z)), main = "Heaviside step", ylim = c(-0.2, 1.2))
abline(h = 0, v = 0, col = "gray70", lty = 2)

# ReLU
plot(z_vals, pmax(0, z_vals), type = "l", lwd = 3, col = "firebrick",
     xlab = "z", ylab = expression(sigma(z)), main = "ReLU: max(0, z)", ylim = c(-0.5, 4))
abline(h = 0, v = 0, col = "gray70", lty = 2)

# Sigmoid
plot(z_vals, 1 / (1 + exp(-z_vals)), type = "l", lwd = 3, col = "darkgreen",
     xlab = "z", ylab = expression(sigma(z)), main = "Logistic sigmoid", ylim = c(-0.2, 1.2))
abline(h = c(0, 0.5, 1), v = 0, col = "gray70", lty = 2)

# Tanh
plot(z_vals, tanh(z_vals), type = "l", lwd = 3, col = "purple4",
     xlab = "z", ylab = expression(sigma(z)), main = "Hyperbolic tangent: tanh(z)", ylim = c(-1.2, 1.2))
abline(h = c(-1, 0, 1), v = 0, col = "gray70", lty = 2)


## ----xor-batch-forward--------------------------------------------------------
X = matrix(c(0, 0,  1, 0,  0, 1,  1, 1), nrow = 4, byrow = TRUE)
W1 = matrix(c(1, 1,  1, 1), nrow = 2, byrow = TRUE)
b1 = c(0, -1);  one_n = rep(1, nrow(X))
Z1 = X %*% t(W1) + one_n %*% t(b1);  A1 = pmax(Z1, 0)
W2 = matrix(c(2, -4), nrow = 1);  b2 = -1
Z2 = A1 %*% t(W2) + one_n * b2;  y_hat = pmax(Z2, 0)
cbind(X, A1 = A1, Z2 = as.vector(Z2), y_hat = as.vector(y_hat))


## ----linear-autoencoder-setup-------------------------------------------------
set.seed(2740); n = 150; p = 3; k = 2
M_mix = matrix(c(3, 2, 1, 0, 1.5, 1, 0, 0, 0.3),
               nrow = 3, byrow = TRUE)
X_raw = matrix(rnorm(n * p), n, p) %*% M_mix
X_tilde = scale(X_raw, center = TRUE, scale = FALSE)
V_k = svd(X_tilde)$v[, 1:k]
P_pca = V_k %*% t(V_k)


## ----linear-autoencoder-pca---------------------------------------------------
ae_loss = function(th) {
  W1 = matrix(th[1:6], p, k);  W2 = matrix(th[7:12], k, p)
  sum((X_tilde - X_tilde %*% W1 %*% W2)^2)
}
opt = optim(rnorm(12, sd = 0.5), ae_loss, method = "BFGS",
            control = list(maxit = 500, reltol = 1e-12))
W1_hat = matrix(opt$par[1:6], p, k)
W2_hat = matrix(opt$par[7:12], k, p)
P_ae = W1_hat %*% W2_hat


## ----linear-autoencoder-compare-pca-------------------------------------------
round(P_pca, 4)


## ----linear-autoencoder-compare-----------------------------------------------
round(P_ae, 4)
max(abs(P_pca - P_ae))


## ----plot-ae-pca,echo=FALSE,fig.width=7.5,fig.height=4.2----------------------
X_pca = X_tilde %*% P_pca
X_ae = X_tilde %*% P_ae
par(mfrow = c(1, 2), mar = c(4, 4, 2.5, 1), mgp = c(2.2, 0.7, 0))
plot(X_tilde[, 1], X_tilde[, 2], pch = 19, col = "gray70",
     xlab = "Feature 1 (centred)", ylab = "Feature 2 (centred)",
     main = "PCA vs Autoencoder reconstruction (x1, x2)")
points(X_pca[, 1], X_pca[, 2], pch = 1, col = "dodgerblue4", cex = 1.3, lwd = 1.5)
points(X_ae[, 1], X_ae[, 2], pch = 4, col = "firebrick", cex = 1.1, lwd = 1.5)
legend("topleft", legend = c("Original 3D data", "PCA (X_tilde V_k V_k^T)", "Autoencoder (X_tilde W_1 W_2)"),
       col = c("gray70", "dodgerblue4", "firebrick"), pch = c(19, 1, 4), bty = "n", cex = 0.85)

# Latent space comparison
Z_pca = X_tilde %*% V_k
Z_ae = X_tilde %*% W1_hat
# Align Z_ae to Z_pca via C = (V_k^T W1_hat)^{-1}
C_mat = t(V_k) %*% W1_hat
Z_ae_aligned = Z_ae %*% solve(C_mat)
plot(Z_pca[, 1], Z_pca[, 2], pch = 1, col = "dodgerblue4", cex = 1.3, lwd = 1.5,
     xlab = "Principal coordinate 1", ylab = "Principal coordinate 2",
     main = "Latent code after basis alignment C^{-1}")
points(Z_ae_aligned[, 1], Z_ae_aligned[, 2], pch = 4, col = "firebrick", cex = 1.1, lwd = 1.5)
legend("topleft", legend = c("PCA scores Z = X_tilde V_k", "Aligned AE code Z_AE C^{-1}"),
       col = c("dodgerblue4", "firebrick"), pch = c(1, 4), bty = "n", cex = 0.85)


## ----convert-Rnw-to-R-part2,warning=FALSE,message=FALSE,echo=FALSE,results='hide'----
rmd_chunks_to_r_temp()

