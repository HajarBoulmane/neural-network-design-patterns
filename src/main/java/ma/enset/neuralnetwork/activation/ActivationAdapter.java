package ma.enset.neuralnetwork.activation;
import java.util.Objects;
public class ActivationAdapter implements ActivationFunction {
 private final OldActivationFunction old;
 public ActivationAdapter(OldActivationFunction old) { this.old=Objects.requireNonNull(old); }
 public double activate(double x) { return old.compute(x); }
}
