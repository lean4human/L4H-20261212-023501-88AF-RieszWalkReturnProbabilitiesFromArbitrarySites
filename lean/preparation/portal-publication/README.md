# Lean4Human publication

**Status: preparing**

The portal freezes the statement below and registers the exact [Lean target](../../targets/proposition/Target.lean). The [Mathesis worksheet](../../PROPOSITION.md) describes source review and admission.

## Title

    Return probabilities from arbitrary starting sites of the Riesz walk

## Original statement

    For the half-line Riesz quantum walk defined by Hanaoka and Konno, compute the probability of being at the starting site $x$ after $t$ steps. Determine it for every starting site $x\in\mathbb{Z}_{\ge 0}$, every time $t\in\mathbb{Z}_{\ge 0}$, and every normalized complex initial state $(a,b)^{\mathsf T}$ at $x$. With $\Psi_0(y)=\delta_{x,y}(a,b)^{\mathsf T}$ the requested probability is
    $$
    p_{x,t}(a,b)=|\Psi_t^L(x)|^2+|\Psi_t^R(x)|^2.
    $$
    
    The Lean target checks the following finite formula for the requested probability. Write $e_{2r}=-r$ and $e_{2r+1}=r+1$. Let $G_j=(\mu_{e_u-e_v})_{0\le u,v< j}$, and let $\Delta_j=\det G_j$ with $\Delta_0=1$. For $0\le u\le j$, let $C_{j,u}$ be the determinant obtained from $G_{j+1}$ by replacing column $u$ with the coordinate vector having a one in row $j$ and zeros elsewhere. Put
    $$
    S_t(j,k)=
    \frac{\left(\displaystyle\sum_{u=0}^j\sum_{v=0}^k
     C_{j,u} C_{k,v}\,\mu_{t+e_u-e_v}\right)^2}
    {\Delta_j\Delta_{j+1}\Delta_k\Delta_{k+1}},
    \qquad
    R_{x,t}(k)=S_t(2x,k)+S_t(2x+1,k).
    $$
    Establish $\Delta_j>0$ for all $j\ge 0$ and verify
    $$
    p_{x,t}(a,b)=|a|^2 R_{x,t}(2x)+|b|^2 R_{x,t}(2x+1).
    $$

## Source or original work

    Ryota Hanaoka and Norio Konno, Return probability and self-similarity of the Riesz walk, Quantum Information and Computation, 2021. The last sentence of Section Six on page fourteen of the cited preprint asks the question.

## Definitions and assumptions

    The state is initially supported at the single site $x$, with $a,b\in\mathbb C$ and $|a|^2+|b|^2=1$. Use the base-four Riesz walk and the evolution $\Psi_{t+1}=U^{(s)}\Psi_t$ from Section Two. Its Riesz moments are $\mu_0=1$ and $\mu_m=2^{-p}$ when $m=\sum_{i=1}^p\varepsilon_i4^{k_i}$ with $p\ge1$, $k_1>\cdots>k_p\ge1$ and $\varepsilon_i\in\{-1,1\}$. All other moments vanish.
