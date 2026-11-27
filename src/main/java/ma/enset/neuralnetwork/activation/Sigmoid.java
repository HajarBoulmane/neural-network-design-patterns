package ma.enset.neuralnetwork.activation;
public class Sigmoid implements ActivationFunction {
 public double activate(double x) { return 1.0/(1.0+Math.exp(-x)); }
}
