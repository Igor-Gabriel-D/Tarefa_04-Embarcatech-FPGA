from migen import *
from litex.soc.interconnect.csr import AutoCSR, CSRStorage, CSRStatus

class DotProductCSR(Module, AutoCSR):
    def __init__(self, N=8, IN_WIDTH=32, OUT_WIDTH=64, verilog_name="dotprod"):
        # ---------- CSRs ----------
        self.start  = CSRStorage(1, name="start")
        self.done   = CSRStatus(1, name="done")
        self.result = CSRStatus(OUT_WIDTH, name="result")

        # cria CSRs individuais dinamicamente
        self.a = []
        self.b = []
        for i in range(N):
            setattr(self, f"a{i}", CSRStorage(IN_WIDTH, name=f"a{i}"))
            setattr(self, f"b{i}", CSRStorage(IN_WIDTH, name=f"b{i}"))
            self.a.append(getattr(self, f"a{i}"))
            self.b.append(getattr(self, f"b{i}"))

        # ---------- sinais internos ----------
        start_sig  = Signal()
        a_sig      = [Signal(IN_WIDTH, name=f"a{i}_sig") for i in range(N)]
        b_sig      = [Signal(IN_WIDTH, name=f"b{i}_sig") for i in range(N)]
        done_sig   = Signal()
        result_sig = Signal(OUT_WIDTH, name="result_sig")

        # ---------- instancia do módulo Verilog ----------
        instance_args = dict(
            i_clk=ClockSignal(),
            i_rst=ResetSignal(),
            i_start=start_sig,
            o_done=done_sig,
            o_result=result_sig
        )
        # adiciona automaticamente entradas a/b
        for i in range(N):
            instance_args[f"i_a{i}"] = a_sig[i]
            instance_args[f"i_b{i}"] = b_sig[i]

        self.specials += Instance("dot_product", **instance_args)

        # ---------- mapeamento CSRs <-> sinais ----------
        comb_list = [
            start_sig.eq(self.start.storage),
            self.done.status.eq(done_sig),
            self.result.status.eq(result_sig)
        ]
        for i in range(N):
            comb_list += [
                a_sig[i].eq(self.a[i].storage),
                b_sig[i].eq(self.b[i].storage)
            ]
        self.comb += comb_list

