function e = radio_tx(cfg, bits, d)
%RADIO_TX Energy to transmit the given bits over distance d, Eq. (1).
near = d < cfg.d0;
e = bits * cfg.Eelec + bits * (near .* (cfg.efs * d.^2) + ~near .* (cfg.emp * d.^4));
end
