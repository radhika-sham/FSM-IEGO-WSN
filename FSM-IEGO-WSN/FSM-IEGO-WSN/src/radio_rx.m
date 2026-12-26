function e = radio_rx(cfg, bits)
%RADIO_RX Energy to receive the given bits, Eq. (2).
e = bits * cfg.Eelec;
end
